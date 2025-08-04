#!/bin/bash

# Script tích hợp OpenVPN vào pfSense GUI
# Usage: ./integrate-openvpn-gui.sh

PFSENSE_IP="192.168.56.103"
PFSENSE_USER="root"

echo "=== Tích hợp OpenVPN vào pfSense GUI ==="
echo ""

function check_openvpn_status() {
    echo "1. Kiểm tra trạng thái OpenVPN service..."
    ssh $PFSENSE_USER@$PFSENSE_IP "service openvpn status"
    
    echo ""
    echo "2. Kiểm tra OpenVPN process..."
    ssh $PFSENSE_USER@$PFSENSE_IP "ps aux | grep openvpn | grep -v grep"
    
    echo ""
    echo "3. Kiểm tra OpenVPN config file..."
    ssh $PFSENSE_USER@$PFSENSE_IP "ls -la /usr/local/etc/openvpn/"
}

function check_gui_integration() {
    echo ""
    echo "4. Kiểm tra pfSense config.xml cho OpenVPN..."
    ssh $PFSENSE_USER@$PFSENSE_IP "grep -i openvpn /cf/conf/config.xml" || echo "Không tìm thấy cấu hình OpenVPN trong config.xml"
    
    echo ""
    echo "5. Kiểm tra OpenVPN interfaces..."
    ssh $PFSENSE_USER@$PFSENSE_IP "ifconfig | grep tun"
}

function create_gui_integration() {
    echo ""
    echo "6. Tạo cấu hình OpenVPN trong pfSense config.xml..."
    
    # Tạo script để thêm OpenVPN config vào pfSense
    cat << 'EOF' > /tmp/add_openvpn_config.php
<?php
require_once("config.inc");
require_once("functions.inc");

// Đọc config hiện tại
$config = parse_config(true);

// Khởi tạo mảng openvpn nếu chưa có
if (!is_array($config['openvpn'])) {
    $config['openvpn'] = array();
}
if (!is_array($config['openvpn']['openvpn-server'])) {
    $config['openvpn']['openvpn-server'] = array();
}

// Tạo server config cho GUI
$server_config = array();
$server_config['vpnid'] = '1';
$server_config['mode'] = 'server_tls_user';
$server_config['authmode'] = 'Local Database';
$server_config['protocol'] = 'UDP4';
$server_config['interface'] = 'wan';
$server_config['local_port'] = '1194';
$server_config['description'] = 'OpenVPN Server (Ansible)';
$server_config['custom_options'] = '';
$server_config['caref'] = 'openvpn-ca';
$server_config['crtref'] = 'openvpn-server';
$server_config['dh_length'] = '2048';
$server_config['ecdh_curve'] = 'prime256v1';
$server_config['certdepth'] = '1';
$server_config['digest'] = 'SHA256';
$server_config['engine'] = 'none';
$server_config['tunnel_network'] = '10.0.8.0/24';
$server_config['tunnel_networkv6'] = '';
$server_config['remote_network'] = '';
$server_config['remote_networkv6'] = '';
$server_config['gwredir'] = '';
$server_config['local_network'] = '192.168.56.0/24';
$server_config['local_networkv6'] = '';
$server_config['maxclients'] = '10';
$server_config['compression'] = 'adaptive';
$server_config['passtos'] = '';
$server_config['client2client'] = '';
$server_config['dynamic_ip'] = 'yes';
$server_config['topology'] = 'subnet';
$server_config['serverbridge_dhcp'] = '';
$server_config['serverbridge_interface'] = '';
$server_config['serverbridge_routegateway'] = '';
$server_config['serverbridge_dhcp_start'] = '';
$server_config['serverbridge_dhcp_end'] = '';
$server_config['dns_domain'] = '';
$server_config['dns_server1'] = '192.168.56.103';
$server_config['dns_server2'] = '8.8.8.8';
$server_config['dns_server3'] = '';
$server_config['dns_server4'] = '';
$server_config['push_register_dns'] = '';
$server_config['ntp_server1'] = '';
$server_config['ntp_server2'] = '';
$server_config['netbios_enable'] = '';
$server_config['netbios_ntype'] = '';
$server_config['netbios_scope'] = '';
$server_config['wins_server1'] = '';
$server_config['wins_server2'] = '';
$server_config['client_mgmt_port'] = '';
$server_config['udp_fast_io'] = '';
$server_config['exit_notify'] = '1';
$server_config['sndrcvbuf'] = '';
$server_config['create_gw'] = 'v4only';
$server_config['verbosity_level'] = '1';

// Thêm server config vào mảng
$config['openvpn']['openvpn-server'][] = $server_config;

// Lưu config
write_config("OpenVPN server added via Ansible integration");

echo "OpenVPN server configuration added to pfSense GUI\n";
?>
EOF

    # Copy và chạy script trên pfSense
    scp /tmp/add_openvpn_config.php $PFSENSE_USER@$PFSENSE_IP:/tmp/
    ssh $PFSENSE_USER@$PFSENSE_IP "php /tmp/add_openvpn_config.php"
    
    # Cleanup
    rm /tmp/add_openvpn_config.php
    ssh $PFSENSE_USER@$PFSENSE_IP "rm /tmp/add_openvpn_config.php"
}

function import_certificates() {
    echo ""
    echo "7. Import certificates vào pfSense GUI..."
    
    # Tạo script để import certificates
    cat << 'EOF' > /tmp/import_certs.php
<?php
require_once("config.inc");
require_once("certs.inc");

$config = parse_config(true);

// Khởi tạo mảng ca và cert nếu chưa có
if (!is_array($config['ca'])) {
    $config['ca'] = array();
}
if (!is_array($config['cert'])) {
    $config['cert'] = array();
}

// Import CA certificate
$ca_crt = file_get_contents('/usr/local/etc/openvpn/pki/ca.crt');
$ca_key = file_get_contents('/usr/local/etc/openvpn/pki/private/ca.key');

if ($ca_crt && $ca_key) {
    $ca = array();
    $ca['refid'] = uniqid();
    $ca['descr'] = 'OpenVPN-CA';
    $ca['crt'] = base64_encode($ca_crt);
    $ca['prv'] = base64_encode($ca_key);
    $ca['serial'] = 0;
    
    $config['ca'][] = $ca;
    echo "CA certificate imported\n";
}

// Import Server certificate
$server_crt = file_get_contents('/usr/local/etc/openvpn/pki/issued/openvpn-server.crt');
$server_key = file_get_contents('/usr/local/etc/openvpn/pki/private/openvpn-server.key');

if ($server_crt && $server_key) {
    $cert = array();
    $cert['refid'] = uniqid();
    $cert['descr'] = 'openvpn-server';
    $cert['crt'] = base64_encode($server_crt);
    $cert['prv'] = base64_encode($server_key);
    $cert['caref'] = $ca['refid'];
    
    $config['cert'][] = $cert;
    echo "Server certificate imported\n";
}

// Lưu config
write_config("OpenVPN certificates imported via Ansible");

echo "Certificates imported successfully\n";
?>
EOF

    # Copy và chạy script trên pfSense
    scp /tmp/import_certs.php $PFSENSE_USER@$PFSENSE_IP:/tmp/
    ssh $PFSENSE_USER@$PFSENSE_IP "php /tmp/import_certs.php"
    
    # Cleanup
    rm /tmp/import_certs.php
    ssh $PFSENSE_USER@$PFSENSE_IP "rm /tmp/import_certs.php"
}

function restart_services() {
    echo ""
    echo "8. Khởi động lại các service cần thiết..."
    ssh $PFSENSE_USER@$PFSENSE_IP "service openvpn restart"
    ssh $PFSENSE_USER@$PFSENSE_IP "/etc/rc.reload_interfaces"
    
    echo ""
    echo "9. Kiểm tra lại trạng thái sau khi restart..."
    ssh $PFSENSE_USER@$PFSENSE_IP "service openvpn status"
}

function final_instructions() {
    echo ""
    echo "=== Hướng dẫn hoàn tất ==="
    echo ""
    echo "Sau khi chạy script này:"
    echo "1. Truy cập pfSense GUI: https://$PFSENSE_IP"
    echo "2. Vào VPN > OpenVPN > Servers"
    echo "3. Bạn sẽ thấy OpenVPN Server (Ansible) trong danh sách"
    echo "4. Có thể chỉnh sửa cấu hình qua GUI nếu cần"
    echo "5. Vào System > Cert. Manager để xem certificates đã import"
    echo ""
    echo "Nếu vẫn không thấy, hãy:"
    echo "- Refresh browser (Ctrl+F5)"
    echo "- Clear browser cache"
    echo "- Đăng xuất và đăng nhập lại pfSense GUI"
}

# Chạy tất cả các function
check_openvpn_status
check_gui_integration
import_certificates
create_gui_integration
restart_services
final_instructions

echo ""
echo "=== Hoàn tất tích hợp OpenVPN vào GUI ==="
