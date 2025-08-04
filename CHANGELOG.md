# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-08-04

### Added
- 🚀 **Initial release** of pfSense OpenVPN Ansible automation
- ✅ **Automated OpenVPN server installation** on pfSense using Ansible
- ✅ **CA and server certificate generation** with customizable parameters
- ✅ **Client certificate management** for multiple users
- ✅ **Static IP assignment** via CCD (Client Configuration Directory)
- ✅ **pfSense GUI integration** for server management
- ✅ **Client certificate import** into pfSense Certificate Manager
- ✅ **Automated .ovpn file generation** with embedded certificates
- ✅ **SSH key authentication setup** for pfSense access
- ✅ **Comprehensive testing scripts** for connection validation
- ✅ **Troubleshooting utilities** and diagnostic tools

### Features
- **Server Configuration**:
  - UDP/TCP protocol support
  - Configurable port (default: 1194)
  - AES-256-GCM encryption
  - SHA256 authentication
  - LZO compression
  - Custom tunnel networks

- **Client Management**:
  - CSV-based user management
  - Individual client certificates
  - Static IP assignment
  - Ready-to-use .ovpn files
  - Cross-platform compatibility

- **GUI Integration**:
  - Server visible in pfSense VPN menu
  - Certificate management via GUI
  - Real-time connection monitoring
  - Log viewing and analysis

- **Automation Scripts**:
  - `setup-ssh-key.sh` - SSH authentication setup
  - `integrate-openvpn-gui.sh` - GUI integration
  - `create-client-certificates.sh` - Client cert generation
  - `import-client-certs-gui.sh` - Certificate import
  - `test-vpn-connection.sh` - Connection testing

### Technical Details
- **Supported pfSense versions**: 2.5+
- **Tested on**: pfSense 2.8.0 CE
- **Ansible version**: 2.9+
- **Python version**: 3.6+
- **OpenVPN version**: 2.6+

### Documentation
- 📖 **Comprehensive README** with step-by-step instructions
- 🤝 **Contributing guidelines** for developers
- 🐛 **Troubleshooting guide** for common issues
- 📋 **Code examples** and configuration templates

### Security
- 🔐 **Strong encryption** (AES-256-GCM + SHA256)
- 🔑 **Individual client certificates** for each user
- 🛡️ **Certificate-based authentication**
- 📝 **Security best practices** documentation
- 🔄 **Certificate backup and recovery** procedures

### Compatibility
- ✅ **Linux clients** (OpenVPN CLI)
- ✅ **Windows clients** (OpenVPN GUI)
- ✅ **macOS clients** (Tunnelblick)
- ✅ **Mobile clients** (OpenVPN Connect)

---

## [Unreleased]

### Planned Features
- [ ] pfSense API integration (when available)
- [ ] Certificate revocation list (CRL) management
- [ ] Multi-server deployment support
- [ ] IPv6 tunnel support
- [ ] Web-based management interface
- [ ] Integration with external Certificate Authorities
- [ ] Advanced firewall rules automation
- [ ] Monitoring and alerting system

### Known Issues
- pfSense 2.8.0 CE does not include API package
- Manual GUI refresh may be required after certificate import
- Some firewall rules may need manual configuration

---

## Version History

| Version | Date | Description |
|---------|------|-------------|
| 1.0.0 | 2025-08-04 | Initial release with full automation |

---

## Migration Guide

### From Manual Setup
If you have an existing manual OpenVPN setup:

1. **Backup existing configuration**:
   ```bash
   ssh root@pfsense-ip "tar -czf /tmp/openvpn-backup.tar.gz /usr/local/etc/openvpn/"
   ```

2. **Stop existing OpenVPN service**:
   ```bash
   ssh root@pfsense-ip "service openvpn stop"
   ```

3. **Run automation**:
   ```bash
   ansible-playbook playbook-server.yml
   ```

4. **Migrate client certificates** (if needed)

### Breaking Changes
None in this initial release.

---

## Support

For support and questions:
- 🐛 [Report Issues](https://github.com/your-username/pfSense-openvpn-ansible/issues)
- 💬 [GitHub Discussions](https://github.com/your-username/pfSense-openvpn-ansible/discussions)
- 📖 [Documentation Wiki](https://github.com/your-username/pfSense-openvpn-ansible/wiki)
