#!/bin/bash

# Script tạo client certificates cho OpenVPN users
# Usage: ./create-client-certificates.sh

PFSENSE_IP="192.168.56.103"
PFSENSE_USER="root"

echo "=== Tạo Client Certificates cho OpenVPN Users ==="
echo ""

# Danh sách users từ CSV
declare -a USERS=(
    "vpn_user1:user1@example.com:VPN User 1:10.0.8.10"
    "vpn_user2:user2@example.com:VPN User 2:10.0.8.11"
    "john_doe:john@company.com:John Doe:10.0.8.12"
    "jane_smith:jane@company.com:Jane Smith:10.0.8.13"
    "admin_user:admin@company.com:Admin User:10.0.8.14"
)

function create_client_cert() {
    local username=$1
    local email=$2
    local full_name=$3
    local static_ip=$4
    
    echo "Tạo certificate cho user: $username ($full_name)"
    
    # Tạo private key cho client
    ssh $PFSENSE_USER@$PFSENSE_IP "openssl genrsa -out /usr/local/etc/openvpn/pki/private/${username}.key 2048"
    
    # Tạo certificate signing request
    ssh $PFSENSE_USER@$PFSENSE_IP "openssl req -new -key /usr/local/etc/openvpn/pki/private/${username}.key \
        -out /usr/local/etc/openvpn/pki/reqs/${username}.req \
        -subj \"/C=VN/ST=Ho Chi Minh/L=Ho Chi Minh City/O=My Organization/CN=${username}/emailAddress=${email}\""
    
    # Tạo client certificate
    ssh $PFSENSE_USER@$PFSENSE_IP "openssl x509 -req -in /usr/local/etc/openvpn/pki/reqs/${username}.req \
        -CA /usr/local/etc/openvpn/pki/ca.crt \
        -CAkey /usr/local/etc/openvpn/pki/private/ca.key \
        -CAcreateserial \
        -out /usr/local/etc/openvpn/pki/issued/${username}.crt \
        -days 3650 \
        -sha256"
    
    # Tạo client configuration file
    ssh $PFSENSE_USER@$PFSENSE_IP "cat > /usr/local/etc/openvpn/clients/${username}.conf << EOF
# OpenVPN Client Configuration for ${username}
# User: ${full_name}
# Email: ${email}
# Static IP: ${static_ip}

client
dev tun
proto udp
remote ${PFSENSE_IP} 1194
resolv-retry infinite
nobind
persist-key
persist-tun
ca ca.crt
cert ${username}.crt
key ${username}.key
remote-cert-tls server
cipher AES-256-GCM
auth SHA256
comp-lzo
verb 3
EOF"
    
    # Tạo CCD configuration cho static IP
    if [ ! -z "$static_ip" ]; then
        ssh $PFSENSE_USER@$PFSENSE_IP "echo 'ifconfig-push ${static_ip} 255.255.255.0' > /usr/local/etc/openvpn/ccd/${username}"
        echo "  ✓ Static IP configured: $static_ip"
    fi
    
    echo "  ✓ Certificate created successfully for $username"
    echo ""
}

function create_ovpn_files() {
    echo "Tạo file .ovpn cho tất cả users..."
    
    for user_data in "${USERS[@]}"; do
        IFS=':' read -r username email full_name static_ip <<< "$user_data"
        
        echo "Tạo file ${username}.ovpn..."
        
        # Tạo file .ovpn với embedded certificates
        ssh $PFSENSE_USER@$PFSENSE_IP "cat > /usr/local/etc/openvpn/clients/${username}.ovpn << 'EOF'
# OpenVPN Client Configuration for ${username}
# User: ${full_name}
# Email: ${email}
# Static IP: ${static_ip}

client
dev tun
proto udp
remote ${PFSENSE_IP} 1194
resolv-retry infinite
nobind
persist-key
persist-tun
remote-cert-tls server
cipher AES-256-GCM
auth SHA256
comp-lzo
verb 3

<ca>
\$(cat /usr/local/etc/openvpn/pki/ca.crt)
</ca>

<cert>
\$(cat /usr/local/etc/openvpn/pki/issued/${username}.crt)
</cert>

<key>
\$(cat /usr/local/etc/openvpn/pki/private/${username}.key)
</key>
EOF"
        
        # Thay thế các placeholder với nội dung thực tế
        ssh $PFSENSE_USER@$PFSENSE_IP "
            ca_content=\$(cat /usr/local/etc/openvpn/pki/ca.crt)
            cert_content=\$(cat /usr/local/etc/openvpn/pki/issued/${username}.crt)
            key_content=\$(cat /usr/local/etc/openvpn/pki/private/${username}.key)
            
            cat > /usr/local/etc/openvpn/clients/${username}.ovpn << EOF
# OpenVPN Client Configuration for ${username}
# User: ${full_name}
# Email: ${email}
# Static IP: ${static_ip}

client
dev tun
proto udp
remote ${PFSENSE_IP} 1194
resolv-retry infinite
nobind
persist-key
persist-tun
remote-cert-tls server
cipher AES-256-GCM
auth SHA256
comp-lzo
verb 3

<ca>
\$ca_content
</ca>

<cert>
\$cert_content
</cert>

<key>
\$key_content
</key>
EOF"
        
        echo "  ✓ File ${username}.ovpn created"
    done
}

function restart_openvpn() {
    echo ""
    echo "Khởi động lại OpenVPN service..."
    ssh $PFSENSE_USER@$PFSENSE_IP "service openvpn restart"
    echo "✓ OpenVPN service restarted"
}

function show_results() {
    echo ""
    echo "=== Kết quả ==="
    echo ""
    echo "Client certificates đã được tạo cho các users:"
    
    for user_data in "${USERS[@]}"; do
        IFS=':' read -r username email full_name static_ip <<< "$user_data"
        echo "  - $username ($full_name) - IP: $static_ip"
    done
    
    echo ""
    echo "Files được tạo trên pfSense:"
    echo "  - Certificates: /usr/local/etc/openvpn/pki/issued/[username].crt"
    echo "  - Private keys: /usr/local/etc/openvpn/pki/private/[username].key"
    echo "  - Config files: /usr/local/etc/openvpn/clients/[username].conf"
    echo "  - OVPN files: /usr/local/etc/openvpn/clients/[username].ovpn"
    echo "  - CCD configs: /usr/local/etc/openvpn/ccd/[username]"
    echo ""
    echo "Để download client configs:"
    echo "  scp root@${PFSENSE_IP}:/usr/local/etc/openvpn/clients/*.ovpn ."
    echo ""
    echo "Để test kết nối:"
    echo "  openvpn --config [username].ovpn"
}

# Chạy tất cả các function
echo "Bắt đầu tạo client certificates..."
echo ""

for user_data in "${USERS[@]}"; do
    IFS=':' read -r username email full_name static_ip <<< "$user_data"
    create_client_cert "$username" "$email" "$full_name" "$static_ip"
done

create_ovpn_files
restart_openvpn
show_results

echo ""
echo "=== Hoàn tất tạo Client Certificates ==="
