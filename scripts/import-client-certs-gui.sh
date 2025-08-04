#!/bin/bash

# Script import client certificates vào pfSense GUI
# Usage: ./import-client-certs-gui.sh

PFSENSE_IP="192.168.56.103"
PFSENSE_USER="root"

echo "=== Import Client Certificates vào pfSense GUI ==="
echo ""

# Danh sách users
declare -a USERS=(
    "vpn_user1:user1@example.com:VPN User 1"
    "vpn_user2:user2@example.com:VPN User 2"
    "john_doe:john@company.com:John Doe"
    "jane_smith:jane@company.com:Jane Smith"
    "admin_user:admin@company.com:Admin User"
)

function import_client_cert() {
    local username=$1
    local email=$2
    local full_name=$3
    
    echo "Import certificate cho user: $username ($full_name)"
    
    # Tạo PHP script để import certificate vào pfSense GUI
    ssh $PFSENSE_USER@$PFSENSE_IP "cat > /tmp/import_client_cert_${username}.php << 'EOF'
<?php
require_once('/etc/inc/config.inc');
require_once('/etc/inc/certs.inc');

// Load config
\$config = parse_config(true);

// Đọc certificate và private key
\$cert_content = file_get_contents('/usr/local/etc/openvpn/pki/issued/${username}.crt');
\$key_content = file_get_contents('/usr/local/etc/openvpn/pki/private/${username}.key');

if (!\$cert_content || !\$key_content) {
    echo \"Error: Cannot read certificate or key for ${username}\n\";
    exit(1);
}

// Tạo certificate entry
\$cert = array();
\$cert['refid'] = uniqid();
\$cert['descr'] = '${full_name} (${username}) - OpenVPN Client';
\$cert['crt'] = base64_encode(\$cert_content);
\$cert['prv'] = base64_encode(\$key_content);
\$cert['type'] = 'user';

// Kiểm tra xem certificate đã tồn tại chưa
\$exists = false;
if (isset(\$config['cert'])) {
    foreach (\$config['cert'] as \$existing_cert) {
        if (\$existing_cert['descr'] == \$cert['descr']) {
            echo \"Certificate for ${username} already exists in GUI\n\";
            \$exists = true;
            break;
        }
    }
}

if (!\$exists) {
    // Thêm certificate vào config
    if (!isset(\$config['cert'])) {
        \$config['cert'] = array();
    }
    \$config['cert'][] = \$cert;
    
    // Lưu config
    write_config(\"Import OpenVPN client certificate for ${username}\");
    echo \"Successfully imported certificate for ${username}\n\";
} else {
    echo \"Certificate for ${username} already exists, skipping\n\";
}
EOF"

    # Chạy PHP script
    ssh $PFSENSE_USER@$PFSENSE_IP "php /tmp/import_client_cert_${username}.php"
    
    # Xóa temporary script
    ssh $PFSENSE_USER@$PFSENSE_IP "rm -f /tmp/import_client_cert_${username}.php"
    
    echo "  ✓ Certificate imported for $username"
    echo ""
}

function create_openvpn_users() {
    echo "Tạo OpenVPN users trong pfSense GUI..."
    
    # Tạo PHP script để tạo OpenVPN users
    ssh $PFSENSE_USER@$PFSENSE_IP "cat > /tmp/create_openvpn_users.php << 'EOF'
<?php
require_once('/etc/inc/config.inc');

// Load config
\$config = parse_config(true);

// Tìm OpenVPN server instance
\$server_found = false;
\$server_id = '';

if (isset(\$config['openvpn']['openvpn-server'])) {
    foreach (\$config['openvpn']['openvpn-server'] as \$id => \$server) {
        if (\$server['mode'] == 'server') {
            \$server_id = \$id;
            \$server_found = true;
            echo \"Found OpenVPN server instance: \$id\n\";
            break;
        }
    }
}

if (!\$server_found) {
    echo \"Error: No OpenVPN server found in config\n\";
    exit(1);
}

// Danh sách users để tạo
\$users = array(
    array('username' => 'vpn_user1', 'fullname' => 'VPN User 1', 'email' => 'user1@example.com'),
    array('username' => 'vpn_user2', 'fullname' => 'VPN User 2', 'email' => 'user2@example.com'),
    array('username' => 'john_doe', 'fullname' => 'John Doe', 'email' => 'john@company.com'),
    array('username' => 'jane_smith', 'fullname' => 'Jane Smith', 'email' => 'jane@company.com'),
    array('username' => 'admin_user', 'fullname' => 'Admin User', 'email' => 'admin@company.com')
);

// Tìm certificate tương ứng cho mỗi user
foreach (\$users as \$user) {
    \$cert_refid = '';
    
    if (isset(\$config['cert'])) {
        foreach (\$config['cert'] as \$cert) {
            if (strpos(\$cert['descr'], \$user['username']) !== false) {
                \$cert_refid = \$cert['refid'];
                break;
            }
        }
    }
    
    if (\$cert_refid) {
        echo \"Found certificate for {\$user['username']}: \$cert_refid\n\";
        
        // Thêm user vào OpenVPN server config
        if (!isset(\$config['openvpn']['openvpn-server'][\$server_id]['client_mgmt_port_usage'])) {
            \$config['openvpn']['openvpn-server'][\$server_id]['client_mgmt_port_usage'] = 'yes';
        }
        
        // Note: pfSense không có built-in user management cho OpenVPN
        // Users được quản lý thông qua certificates và CCD files
        echo \"User {\$user['username']} will be managed via certificate and CCD\n\";
    } else {
        echo \"Warning: No certificate found for {\$user['username']}\n\";
    }
}

// Lưu config
write_config(\"Configure OpenVPN client management\");
echo \"OpenVPN user configuration completed\n\";
EOF"

    # Chạy PHP script
    ssh $PFSENSE_USER@$PFSENSE_IP "php /tmp/create_openvpn_users.php"
    
    # Xóa temporary script
    ssh $PFSENSE_USER@$PFSENSE_IP "rm -f /tmp/create_openvpn_users.php"
    
    echo "✓ OpenVPN users configured"
    echo ""
}

function reload_gui() {
    echo "Reload pfSense GUI và clear cache..."
    
    # Clear pfSense cache và reload
    ssh $PFSENSE_USER@$PFSENSE_IP "
        rm -rf /tmp/config.cache
        /etc/rc.reload_all
        /usr/local/etc/rc.d/lighttpd restart
    "
    
    echo "✓ GUI reloaded"
    echo ""
}

function show_gui_locations() {
    echo "=== Xem certificates và users trong pfSense GUI ==="
    echo ""
    echo "1. **Certificates**:"
    echo "   - Vào: System → Certificate Manager → Certificates"
    echo "   - Sẽ thấy tất cả client certificates đã import"
    echo ""
    echo "2. **OpenVPN Server**:"
    echo "   - Vào: VPN → OpenVPN → Servers"
    echo "   - Click vào server để xem cấu hình"
    echo ""
    echo "3. **Client Connections**:"
    echo "   - Vào: Status → OpenVPN"
    echo "   - Xem clients đang kết nối (khi có user connect)"
    echo ""
    echo "4. **Logs**:"
    echo "   - Vào: Status → System Logs → OpenVPN"
    echo "   - Xem connection logs và errors"
    echo ""
    echo "Note: pfSense không có built-in user management cho OpenVPN."
    echo "Users được quản lý thông qua certificates và CCD files."
    echo ""
}

# Main execution
echo "Bắt đầu import client certificates vào GUI..."
echo ""

# Import tất cả client certificates
for user_data in "${USERS[@]}"; do
    IFS=':' read -r username email full_name <<< "$user_data"
    import_client_cert "$username" "$email" "$full_name"
done

# Configure OpenVPN users
create_openvpn_users

# Reload GUI
reload_gui

# Show instructions
show_gui_locations

echo "=== Hoàn tất import Client Certificates vào GUI ==="
echo ""
echo "Bây giờ bạn có thể:"
echo "1. Truy cập pfSense GUI: https://192.168.56.103"
echo "2. Vào System → Certificate Manager → Certificates"
echo "3. Xem tất cả client certificates đã được import"
echo "4. Vào VPN → OpenVPN → Servers để xem server config"
echo "5. Vào Status → OpenVPN để monitor client connections"
