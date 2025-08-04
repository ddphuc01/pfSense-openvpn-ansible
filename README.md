# pfSense OpenVPN Ansible Automation

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Ansible](https://img.shields.io/badge/Ansible-2.9%2B-red.svg)](https://www.ansible.com/)
[![pfSense](https://img.shields.io/badge/pfSense-2.5%2B-blue.svg)](https://www.pfsense.org/)

Tự động hóa việc cài đặt và cấu hình OpenVPN server trên pfSense router sử dụng Ansible, bao gồm tạo client certificates và quản lý users.

## 🚀 Tính năng

- ✅ **Tự động cài đặt OpenVPN server** trên pfSense
- ✅ **Tạo CA và server certificates** tự động
- ✅ **Quản lý client certificates** cho nhiều users
- ✅ **Static IP assignment** cho từng client
- ✅ **Tích hợp với pfSense GUI** để quản lý
- ✅ **Tạo file .ovpn** sẵn sàng sử dụng
- ✅ **Scripts hỗ trợ** test và troubleshoot

## 📋 Yêu cầu

### pfSense Router:
- pfSense 2.5+ (tested on 2.8.0 CE)
- SSH access enabled
- Root user access
- Network connectivity từ Ansible control machine

### Ansible Control Machine:
- Ansible 2.9+
- Python 3.6+
- SSH client
- OpenVPN client (để test)

## 🛠️ Cài đặt

### 1. Clone repository
```bash
git clone https://github.com/your-username/pfSense-openvpn-ansible.git
cd pfSense-openvpn-ansible
```

### 2. Cấu hình SSH key authentication
```bash
# Tạo SSH key pair (nếu chưa có)
ssh-keygen -t rsa -b 4096 -f ~/.ssh/pfsense_key

# Copy public key lên pfSense
./scripts/setup-ssh-key.sh
```

### 3. Cập nhật inventory
```bash
# Chỉnh sửa inventory.yml với IP của pfSense
vim inventory.yml
```

### 4. Cấu hình variables
```bash
# Chỉnh sửa group_vars/pfsense.yml
vim group_vars/pfsense.yml
```

### 5. Cập nhật danh sách users
```bash
# Chỉnh sửa users.csv với thông tin users
vim users.csv
```

## 🚀 Sử dụng

### Bước 1: Cài đặt OpenVPN Server
```bash
ansible-playbook playbook-server.yml
```

### Bước 2: Tích hợp vào pfSense GUI
```bash
./scripts/integrate-openvpn-gui.sh
```

### Bước 3: Tạo Client Certificates
```bash
./scripts/create-client-certificates.sh
```

### Bước 4: Import Certificates vào GUI
```bash
./scripts/import-client-certs-gui.sh
```

### Bước 5: Test kết nối
```bash
# Test với user cụ thể
./scripts/test-vpn-connection.sh vpn_user1

# Kết nối VPN
sudo openvpn --config client-configs/vpn_user1.ovpn
```

## 📁 Cấu trúc Project

```
pfSense-openvpn-ansible/
├── README.md                          # Tài liệu này
├── inventory.yml                      # Ansible inventory
├── ansible.cfg                        # Ansible configuration
├── requirements.txt                   # Python dependencies
├── users.csv                          # Danh sách users
├── group_vars/
│   └── pfsense.yml                   # Variables configuration
├── roles/
│   ├── openvpn-server/               # Server installation role
│   └── openvpn-clients/              # Client management role
├── playbook-server.yml               # Server installation playbook
├── playbook-client.yml               # Client certificate playbook
├── scripts/
│   ├── setup-ssh-key.sh             # SSH key setup
│   ├── integrate-openvpn-gui.sh     # GUI integration
│   ├── create-client-certificates.sh # Client cert creation
│   ├── import-client-certs-gui.sh   # Import certs to GUI
│   └── test-vpn-connection.sh       # Connection testing
└── client-configs/                   # Generated .ovpn files
    ├── vpn_user1.ovpn
    ├── vpn_user2.ovpn
    └── ...
```

## ⚙️ Cấu hình

### Server Settings (group_vars/pfsense.yml)
```yaml
pfsense_openvpn:
  server:
    port: 1194
    protocol: udp
    network: "10.0.8.0"
    netmask: "255.255.255.0"
    cipher: "AES-256-GCM"
    auth_algorithm: "SHA256"
```

### User Management (users.csv)
```csv
username,email,password,full_name,static_ip
vpn_user1,user1@example.com,SecurePassword123!,VPN User 1,10.0.8.10
john_doe,john@company.com,JohnPass2024!,John Doe,10.0.8.12
```

## 🔧 Quản lý trong pfSense GUI

### Truy cập GUI:
1. Mở browser: `https://your-pfsense-ip`
2. Login với admin credentials

### Xem OpenVPN Server:
- **VPN → OpenVPN → Servers**: Xem server configuration
- **Status → OpenVPN**: Monitor client connections
- **System → Certificate Manager**: Quản lý certificates

### Logs và Monitoring:
- **Status → System Logs → OpenVPN**: Connection logs
- **Diagnostics → Command Prompt**: Manual commands

## 🔍 Troubleshooting

### Kiểm tra kết nối pfSense:
```bash
ping your-pfsense-ip
ssh root@your-pfsense-ip
```

### Kiểm tra OpenVPN service:
```bash
ssh root@your-pfsense-ip "service openvpn status"
ssh root@your-pfsense-ip "service openvpn restart"
```

### Kiểm tra certificates:
```bash
ssh root@your-pfsense-ip "ls -la /usr/local/etc/openvpn/pki/"
```

### Xem logs:
```bash
ssh root@your-pfsense-ip "tail -f /var/log/openvpn.log"
```

### Các lỗi thường gặp:

| Lỗi | Nguyên nhân | Giải pháp |
|-----|-------------|-----------|
| Connection timeout | Firewall block port 1194 | Kiểm tra firewall rules |
| Certificate error | Invalid/expired cert | Tạo lại certificates |
| Authentication failed | Wrong credentials | Kiểm tra client config |
| Network unreachable | Routing issues | Kiểm tra network config |

## 🔐 Bảo mật

### Best Practices:
- ✅ Backup certificates thường xuyên
- ✅ Sử dụng strong passwords
- ✅ Monitor client connections
- ✅ Revoke unused certificates
- ✅ Update pfSense và OpenVPN regularly

### Backup Certificates:
```bash
ssh root@your-pfsense-ip "tar -czf /tmp/openvpn-backup.tar.gz /usr/local/etc/openvpn/pki/"
scp root@your-pfsense-ip:/tmp/openvpn-backup.tar.gz ./backups/
```

## 📱 Client Setup

### Linux:
```bash
sudo openvpn --config client.ovpn
```

### Windows:
1. Cài đặt OpenVPN GUI
2. Import file .ovpn
3. Connect

### macOS:
1. Cài đặt Tunnelblick
2. Import file .ovpn
3. Connect

### Mobile (iOS/Android):
1. Cài đặt OpenVPN Connect
2. Import file .ovpn
3. Connect

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [pfSense](https://www.pfsense.org/) - The world's most trusted open source firewall
- [OpenVPN](https://openvpn.net/) - Secure VPN solution
- [Ansible](https://www.ansible.com/) - IT automation platform

## 📞 Support

- 🐛 **Issues**: [GitHub Issues](https://github.com/your-username/pfSense-openvpn-ansible/issues)
- 📖 **Documentation**: [Wiki](https://github.com/your-username/pfSense-openvpn-ansible/wiki)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/your-username/pfSense-openvpn-ansible/discussions)

---

⭐ **Nếu project này hữu ích, hãy cho một star!** ⭐
