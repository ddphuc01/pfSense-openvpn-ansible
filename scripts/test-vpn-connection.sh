#!/bin/bash

# Script test kết nối VPN với OpenVPN clients
# Usage: ./test-vpn-connection.sh [username]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLIENT_CONFIGS_DIR="$SCRIPT_DIR/../client-configs"

function show_usage() {
    echo "Usage: $0 [username]"
    echo ""
    echo "Available users:"
    ls -1 $CLIENT_CONFIGS_DIR/*.ovpn 2>/dev/null | sed 's/.*\///' | sed 's/\.ovpn$//' | sed 's/^/  - /'
    echo ""
    echo "Examples:"
    echo "  $0 vpn_user1"
    echo "  $0 john_doe"
    echo ""
}

function test_connection() {
    local username=$1
    local ovpn_file="$CLIENT_CONFIGS_DIR/${username}.ovpn"
    
    if [ ! -f "$ovpn_file" ]; then
        echo "❌ File $ovpn_file không tồn tại!"
        show_usage
        exit 1
    fi
    
    echo "=== Test kết nối VPN cho user: $username ==="
    echo ""
    echo "File config: $ovpn_file"
    echo ""
    
    # Kiểm tra OpenVPN có được cài đặt không
    if ! command -v openvpn &> /dev/null; then
        echo "❌ OpenVPN client chưa được cài đặt!"
        echo ""
        echo "Để cài đặt OpenVPN client:"
        echo "  Ubuntu/Debian: sudo apt install openvpn"
        echo "  CentOS/RHEL: sudo yum install openvpn"
        echo "  macOS: brew install openvpn"
        echo ""
        exit 1
    fi
    
    echo "✓ OpenVPN client đã được cài đặt"
    echo ""
    
    # Hiển thị thông tin cấu hình
    echo "Thông tin cấu hình VPN:"
    grep -E "^(remote|proto|port|cipher|auth)" "$ovpn_file" | while read line; do
        echo "  $line"
    done
    echo ""
    
    # Hỏi user có muốn test kết nối không
    read -p "Bạn có muốn test kết nối VPN không? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Hủy test kết nối."
        exit 0
    fi
    
    echo ""
    echo "🔄 Đang test kết nối VPN..."
    echo "   (Nhấn Ctrl+C để dừng)"
    echo ""
    
    # Chạy OpenVPN với timeout
    timeout 30s sudo openvpn --config "$ovpn_file" --verb 3
    
    local exit_code=$?
    echo ""
    
    if [ $exit_code -eq 124 ]; then
        echo "⏰ Test kết nối timeout sau 30 giây"
        echo "   Nếu thấy 'Initialization Sequence Completed' thì kết nối thành công!"
    elif [ $exit_code -eq 0 ]; then
        echo "✅ Kết nối VPN thành công!"
    else
        echo "❌ Kết nối VPN thất bại (exit code: $exit_code)"
        echo ""
        echo "Các lỗi thường gặp:"
        echo "  - Firewall chặn port 1194/UDP"
        echo "  - pfSense chưa start OpenVPN service"
        echo "  - Network không thể reach pfSense IP"
        echo "  - Certificate/key không hợp lệ"
    fi
}

function show_connection_info() {
    echo ""
    echo "=== Thông tin kết nối VPN ==="
    echo ""
    echo "Server: 192.168.56.103:1194 (UDP)"
    echo "Tunnel network: 10.0.8.0/24"
    echo ""
    echo "Static IP assignments:"
    echo "  - vpn_user1: 10.0.8.10"
    echo "  - vpn_user2: 10.0.8.11"
    echo "  - john_doe: 10.0.8.12"
    echo "  - jane_smith: 10.0.8.13"
    echo "  - admin_user: 10.0.8.14"
    echo ""
    echo "Để kết nối VPN:"
    echo "  Linux: sudo openvpn --config [username].ovpn"
    echo "  Windows: Import file .ovpn vào OpenVPN GUI"
    echo "  macOS: Import file .ovpn vào Tunnelblick"
    echo "  Mobile: Import file .ovpn vào OpenVPN Connect app"
    echo ""
}

function check_server_status() {
    echo "=== Kiểm tra trạng thái OpenVPN Server ==="
    echo ""
    
    # Ping pfSense
    if ping -c 1 192.168.56.103 &> /dev/null; then
        echo "✓ pfSense server (192.168.56.103) có thể ping được"
    else
        echo "❌ Không thể ping pfSense server (192.168.56.103)"
        echo "   Kiểm tra network connection"
        return 1
    fi
    
    # Check OpenVPN port
    if nc -z -u 192.168.56.103 1194 2>/dev/null; then
        echo "✓ OpenVPN port 1194/UDP đang mở"
    else
        echo "❌ OpenVPN port 1194/UDP không thể kết nối"
        echo "   Kiểm tra OpenVPN service và firewall rules"
    fi
    
    echo ""
}

# Main script
if [ $# -eq 0 ]; then
    show_usage
    show_connection_info
    check_server_status
    exit 0
fi

USERNAME=$1
test_connection "$USERNAME"
