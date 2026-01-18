# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-01-18

### Added
- Initial release of Claude Code Slack Notifications
- Automated installation script (`install.sh`)
- Notification script with rich Slack Block Kit formatting
- Support for global and project-specific configurations
- Environment variable-based webhook URL management
- Status-based emoji indicators (✅ success, ❌ error, ⏸️ interrupted, etc.)
- Comprehensive documentation in English and Korean
- Example configuration files
- MIT License

### Features
- Real-time Slack notifications when Claude Code completes tasks
- Rich message formatting with project info, status, timestamp
- Transcript summary (truncated to 1000 characters)
- Color-coded messages based on completion status
- Error handling and validation
- Backup of existing settings during installation

### Documentation
- Complete README with installation and usage instructions
- Troubleshooting guide
- Customization examples
- Bilingual support (English/Korean)

## [Unreleased]

### Planned
- Support for custom message templates
- Multiple webhook URL support (different channels for different projects)
- Filter options for specific stop reasons
- GitHub Actions integration examples
- Docker support
- Additional notification platforms (Discord, Teams, etc.)
