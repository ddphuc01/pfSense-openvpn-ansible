#!/bin/bash

# Script thiết lập SSH key authentication cho pfSense
# Usage: ./setup-ssh-key.sh

PFSENSE_IP="192.168.56.103"
PFSENSE_USER="root"
SSH_KEY_PATH="$HOME/.ssh/id_rsa"

echo "=== Thiết lập SSH Key Authentication cho pfSense ==="
echo "pfSense IP: $PFSENSE_IP"
echo "SSH User: $PFSENSE_USER"
echo ""

# Kiểm tra SSH key có tồn tại không
if [ ! -f "$SSH_KEY_PATH" ]; then
    echo "SSH key không tồn tại. Đang tạo SSH key mới..."
    ssh-keygen -t rsa -b 4096 -f "$SSH_KEY_PATH" -N ""
    echo "✓ Đã tạo SSH key tại: $SSH_KEY_PATH"
else
    echo "✓ SSH key đã tồn tại tại: $SSH_KEY_PATH"
fi

echo ""
echo "=== Bước 1: Copy SSH key lên pfSense ==="
echo "Bạn sẽ cần nhập mật khẩu root của pfSense..."

# Copy SSH key lên pfSense
ssh-copy-id -i "${SSH_KEY_PATH}.pub" $PFSENSE_USER@$PFSENSE_IP

if [ $? -eq 0 ]; then
    echo "✓ Đã copy SSH key thành công"
else
    echo "✗ Lỗi khi copy SSH key. Thử phương pháp thủ công..."
    
    echo ""
    echo "=== Phương pháp thủ công ==="
    echo "1. Copy nội dung public key sau:"
    echo "----------------------------------------"
    cat "${SSH_KEY_PATH}.pub"
    echo "----------------------------------------"
    echo ""
    echo "2. Đăng nhập vào pfSense GUI: https://$PFSENSE_IP"
    echo "3. Vào System > User Manager"
    echo "4. Chỉnh sửa user 'root'"
    echo "5. Paste public key vào mục 'Authorized SSH Keys'"
    echo "6. Lưu thay đổi"
    echo ""
    read -p "Nhấn Enter sau khi đã thực hiện các bước trên..."
fi

echo ""
echo "=== Bước 2: Test SSH key authentication ==="
ssh -o PasswordAuthentication=no -o ConnectTimeout=10 $PFSENSE_USER@$PFSENSE_IP "echo 'SSH key authentication thành công!'"

if [ $? -eq 0 ]; then
    echo "✓ SSH key authentication hoạt động tốt"
    
    echo ""
    echo "=== Bước 3: Test Ansible connection ==="
    cd /home/phuc/pfSense-openvpn-ansible
    ansible pfsense -m ping
    
    if [ $? -eq 0 ]; then
        echo "✓ Ansible có thể kết nối đến pfSense"
    else
        echo "✗ Ansible vẫn chưa thể kết nối. Kiểm tra lại cấu hình."
    fi
else
    echo "✗ SSH key authentication chưa hoạt động"
    echo "Vui lòng kiểm tra lại các bước cấu hình"
fi

echo ""
echo "=== Hoàn tất thiết lập SSH Key ==="
