# 📋 Changelog

All relevant changes and releases of the project.
... ---

# 📅 Changelog – system-info

## [v1.5] - 2024-03-23

### ✨ New Additions
- Support for Proxmox-specific system information
- Enhanced RAID and ZFS pool status display
- Clear disk information with SMART status
- Hardware information (CPU, RAM, network)

- Installation script for automatic dependency checking and installation of missing packages (optimized for Debian-based systems)

### 🛠️ Improvements
- Version number now managed centrally via a variable
- Direct installation possible with a one-liner `wget`
- README completely revised and updated

### 🔧 Bug Fixes
- Correct handling of the `--nocolor` option
- Fixed an issue with SMART status detection

## [v1.0] – Initial Release – 2025-03-23