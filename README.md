# 🔧 system-info – Comprehensive system diagnostics tool for Linux

**system-info** is a powerful Bash script that clearly displays detailed information specifically about Proxmox hosts, as well as hard drive, RAID status and general hardware information.

---

## 🚀 Quick Start

**Installation on Debian/Ubuntu** (copy this command directly into the terminal):

```bash
wget -qO /tmp/install-system-info.sh https://raw.githubusercontent.com/gkochAT/system-info/main/install-system-info.sh && bash /tmp/install-system-info.sh
```

This command downloads the installation script and executes it directly.

---

## 📖 Description

The **system-info** tool provides you with the following comprehensive information about your system:

- 🖥️ Operating system (OS) and kernel version
- ⏱️ Hostname and uptime
- 🖧 Network interfaces with IPv4 addresses
- 🔍 Hardware type (virtual or physical)
- 📟 CPU type, number of cores and threads
- 💾 RAM, including module data
- 📀 Hard drive information and SMART status
- 🗃️ RAID configuration (mdadm)
- 🗂️ ZFS pool status

---

## 🛠️ Available parameters

| Option         | Description                            |
|----------------|----------------------------------------|
| `--version`    | Show script version                    |
| `--uninstall`  | Remove script                          |
| `--nocolor`    | Display output without color coding    |
| `--help`       | Help and overview of options           |

**Examples:**

```bash
system-info --version
system-info --nocolor
system-info --help
system-info --uninstall
```

---

## 📥 Manual installation

Alternatively, you can also install **system-info** manually:

### 1. Download installation script

```bash
wget -qO /tmp/install-system-info.sh https://raw.githubusercontent.com/gkochAT/system-info/main/install-system-info.sh
```

### 2. Make the installation script executable

```bash
chmod +x /tmp/install-system-info.sh
```

### 3. Start installation

```bash
sudo bash /tmp/install-system-info.sh
```

---

## ⚙️ Requirements

- **Linux operating system** (ideally a Debian-based distribution like Ubuntu)
- **sudo** privileges for installing packages
- One of the supported package managers (`apt-get`, `yum`, `pacman`)

---

## 🖥️ Supported distributions

- ✅ Debian / Ubuntu

---

## 📄 License

This project is released under the **MIT License** – see the [LICENSE](LICENSE) file in the repository.

---

## 🤝 Get Involved

Your suggestions and improvements are welcome!

Feel free to open a [Issue](https://github.com/gkochAT/system-info/issues) or create one [Pull Request](https://github.com/gkochAT/system-info/pulls).

---

## 📬 Contact & Support

Guenther Koch
GitHub: [gkochAT](https://github.com/gkochAT) 

---

🎉 **Have fun with system info!** 🎉

