# Client Configuration Files

Thư mục này chứa các file cấu hình OpenVPN client (.ovpn) được tạo tự động cho từng user.

## 📁 Nội dung

Sau khi chạy script `create-client-certificates.sh`, thư mục này sẽ chứa:

```
client-configs/
├── README.md           # File này
├── vpn_user1.ovpn     # Client config cho vpn_user1
├── vpn_user2.ovpn     # Client config cho vpn_user2
├── john_doe.ovpn      # Client config cho john_doe
├── jane_smith.ovpn    # Client config cho jane_smith
└── admin_user.ovpn    # Client config cho admin_user
```

## 🔐 Bảo mật

**⚠️ QUAN TRỌNG**: Các file .ovpn chứa:
- Private keys của client
- Client certificates
- CA certificate

**Không được commit các file này lên Git!** (đã được exclude trong .gitignore)

## 📱 Sử dụng

### Linux:
```bash
sudo openvpn --config vpn_user1.ovpn
```

### Windows:
1. Cài đặt OpenVPN GUI
2. Copy file .ovpn vào thư mục config
3. Right-click OpenVPN icon → Connect

### macOS:
1. Cài đặt Tunnelblick
2. Double-click file .ovpn để import
3. Connect từ menu bar

### Mobile:
1. Cài đặt OpenVPN Connect app
2. Import file .ovpn
3. Connect

## 🔄 Phân phối

### Cách an toàn để gửi file .ovpn cho users:

1. **Email encrypted**: Sử dụng PGP/GPG encryption
2. **Secure file sharing**: Google Drive, Dropbox với password protection
3. **USB drive**: Giao trực tiếp
4. **Internal file server**: Qua company intranet

### Không nên:
- ❌ Gửi qua email thường
- ❌ Upload lên public cloud không mã hóa
- ❌ Gửi qua chat/messaging apps
- ❌ Commit vào Git repository

## 🧪 Test kết nối

```bash
# Test với user cụ thể
../scripts/test-vpn-connection.sh vpn_user1

# Hoặc kết nối trực tiếp
sudo openvpn --config vpn_user1.ovpn
```

## 📋 Thông tin kỹ thuật

Mỗi file .ovpn chứa:
- **Server**: 192.168.56.103:1194 (UDP)
- **Encryption**: AES-256-GCM
- **Authentication**: SHA256
- **Compression**: LZO
- **Static IP**: Được assign tự động theo user

## 🔧 Troubleshooting

### File không tồn tại:
```bash
# Tạo lại client certificates
../scripts/create-client-certificates.sh
```

### Lỗi kết nối:
```bash
# Kiểm tra server status
../scripts/test-vpn-connection.sh

# Xem logs
sudo openvpn --config vpn_user1.ovpn --verb 4
```

### File bị corrupt:
```bash
# Download lại từ pfSense
scp root@192.168.56.103:/usr/local/etc/openvpn/clients/*.ovpn .
```
