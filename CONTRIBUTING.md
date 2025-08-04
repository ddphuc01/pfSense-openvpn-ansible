# Contributing to pfSense OpenVPN Ansible Automation

Cảm ơn bạn quan tâm đến việc đóng góp cho project này! 🎉

## 🚀 Cách đóng góp

### 1. Fork và Clone
```bash
# Fork repository trên GitHub
# Clone fork về máy local
git clone https://github.com/your-username/pfSense-openvpn-ansible.git
cd pfSense-openvpn-ansible
```

### 2. Tạo branch mới
```bash
git checkout -b feature/your-feature-name
# hoặc
git checkout -b bugfix/your-bugfix-name
```

### 3. Thực hiện thay đổi
- Viết code clean và có comment
- Follow coding standards
- Test thoroughly trên environment thực

### 4. Commit changes
```bash
git add .
git commit -m "feat: add amazing new feature"
# hoặc
git commit -m "fix: resolve connection timeout issue"
```

### 5. Push và tạo Pull Request
```bash
git push origin feature/your-feature-name
```

## 📝 Commit Message Guidelines

Sử dụng format sau cho commit messages:

```
type(scope): description

[optional body]

[optional footer]
```

### Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

### Examples:
```
feat(server): add support for TCP protocol
fix(client): resolve certificate validation error
docs(readme): update installation instructions
```

## 🧪 Testing

### Trước khi submit PR:
1. **Test trên pfSense thực tế**
2. **Verify tất cả scripts hoạt động**
3. **Check documentation accuracy**
4. **Ensure backward compatibility**

### Test Environment:
- pfSense 2.5+ (preferably latest)
- Ansible 2.9+
- Fresh pfSense installation

## 📋 Code Standards

### Ansible Playbooks:
- Sử dụng YAML syntax chuẩn
- Indent với 2 spaces
- Descriptive task names
- Use variables thay vì hardcode values

### Shell Scripts:
- Include shebang: `#!/bin/bash`
- Use `set -e` for error handling
- Comment complex logic
- Validate inputs

### Documentation:
- Update README.md nếu cần
- Add comments trong code
- Include examples

## 🐛 Bug Reports

Khi report bug, hãy include:

### Environment:
- pfSense version
- Ansible version
- OS của control machine
- Network topology

### Steps to Reproduce:
1. Detailed steps
2. Expected behavior
3. Actual behavior
4. Error messages/logs

### Example:
```
**Environment:**
- pfSense: 2.8.0 CE
- Ansible: 2.15.0
- Control OS: Ubuntu 22.04

**Issue:**
OpenVPN server fails to start after installation

**Steps:**
1. Run `ansible-playbook playbook-server.yml`
2. Check service status
3. Server shows as stopped

**Expected:** Server should be running
**Actual:** Service fails to start
**Error:** [paste error logs here]
```

## 💡 Feature Requests

Khi suggest features:

1. **Describe the problem** you're trying to solve
2. **Explain your proposed solution**
3. **Consider alternatives** you've thought about
4. **Additional context** or examples

## 🔍 Code Review Process

### PR Requirements:
- [ ] Clear description of changes
- [ ] Tests pass on real pfSense
- [ ] Documentation updated
- [ ] No breaking changes (or clearly documented)
- [ ] Follows coding standards

### Review Criteria:
- **Functionality**: Does it work as intended?
- **Security**: No security vulnerabilities?
- **Performance**: Efficient implementation?
- **Maintainability**: Clean, readable code?

## 📚 Development Setup

### Prerequisites:
```bash
# Install Ansible
pip install ansible

# Install development tools
pip install ansible-lint yamllint
```

### Local Testing:
```bash
# Lint Ansible playbooks
ansible-lint playbook-*.yml

# Lint YAML files
yamllint .

# Test connectivity
ansible -i inventory.yml pfsense-router -m ping
```

## 🎯 Areas for Contribution

### High Priority:
- [ ] Support for pfSense 2.7+ API integration
- [ ] Certificate revocation management
- [ ] Multi-server deployment
- [ ] IPv6 support

### Medium Priority:
- [ ] Web-based management interface
- [ ] Integration with external CA
- [ ] Advanced firewall rules automation
- [ ] Monitoring and alerting

### Documentation:
- [ ] Video tutorials
- [ ] More troubleshooting guides
- [ ] Translation to other languages
- [ ] Wiki pages

## 🤝 Community

### Communication:
- **GitHub Issues**: Bug reports và feature requests
- **GitHub Discussions**: General questions và ideas
- **Pull Requests**: Code contributions

### Be Respectful:
- Use welcoming và inclusive language
- Respect different viewpoints
- Focus on constructive feedback
- Help others learn

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

## 🙏 Recognition

Contributors sẽ được recognition trong:
- README.md contributors section
- Release notes
- GitHub contributors page

---

**Happy Contributing!** 🚀
