#!/bin/bash
# system-info-install.sh
# This script checks the dependencies, installs the system-info script
# to /usr/local/bin/system-info and asks at the end if it should be executed directly.

# Version information and notice
echo "system-info-install v1.0"
echo "Note: This installation script is optimized for Debian-based systems."

TARGET="/usr/local/bin/system-info"

# Function to check dependencies including installation of missing packages
check_dependencies() {
    missing=()
    # All commands are now considered required
    required=("dmidecode" "ip" "awk" "nproc" "lscpu" "smartctl" "lsblk" "mdadm" "zpool")
    
    # Associative array for mapping commands to package names (example for Debian/Ubuntu)
    declare -A cmd_to_pkg
    cmd_to_pkg=(
        [dmidecode]="dmidecode"
        [ip]="iproute2"
        [awk]="gawk"
        [nproc]="coreutils"
        [lscpu]="util-linux"
        [smartctl]="smartmontools"
        [lsblk]="util-linux"
        [mdadm]="mdadm"
        [zpool]="zfsutils-linux"
    )
    
    echo "Checking dependencies..."
    for cmd in "${required[@]}"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing+=("$cmd")
            echo "Missing dependency: $cmd (required)"
        fi
    done
    
    if [ ${#missing[@]} -ne 0 ]; then
        echo ""
        echo "The following required modules are missing: ${missing[*]}"
        read -p "Do you want to install these modules automatically? (y/n): " answer
        if [[ "$answer" =~ ^[Yy]$ ]]; then
            # Create a list of package names (excluding duplicates)
            packages=()
            for cmd in "${missing[@]}"; do
                pkg=${cmd_to_pkg[$cmd]}
                if [[ ! " ${packages[*]} " =~ " ${pkg} " ]]; then
                    packages+=("$pkg")
                fi
            done
            echo "The following packages will be installed: ${packages[*]}"
            # Detect the package manager and perform the installation
            if command -v apt-get >/dev/null 2>&1; then
                sudo apt-get update && sudo apt-get install -y "${packages[@]}"
            elif command -v yum >/dev/null 2>&1; then
                sudo yum install -y "${packages[@]}"
            elif command -v pacman >/dev/null 2>&1; then
                sudo pacman -S --noconfirm "${packages[@]}"
            else
                echo "No supported package manager found. Please install the missing packages manually."
                exit 1
            fi
            echo "Installation complete. Checking dependencies again..."
            check_dependencies
        else
            echo "Please install the missing modules: ${missing[*]}"
            exit 1
        fi
    fi
}

# Check dependencies
check_dependencies

echo "Installing system-info to $TARGET ..."

# Write the actual system-info script after TARGET
cat << 'EOF' > "$TARGET"
#!/bin/bash
# system-info v1.5
# A comprehensive system diagnostic tool for outputting important hardware and system information
# Note: This script does NOT check dependencies.
# All parameters apply to system-info.

# Versionsvariable
version="v1.5"

TARGET="/usr/local/bin/system-info"

# Define colors
BOLD="\e[1m"
CYAN="\e[36m"
YELLOW="\e[33m"
MAGENTA="\e[35m"
RESET="\e[0m"

# Process options
while [[ "$1" == --* ]]; do
    case "$1" in
        --nocolor)
            BOLD=""
            CYAN=""
            YELLOW=""
            MAGENTA=""
            RESET=""
            shift
            ;;
        --version)
            echo "system-info $version"
            exit 0
            ;;
        --uninstall)
            rm -f "$TARGET"
            echo "✅ system info was removed."
            exit 0
            ;;
        --help)
            echo "Usage: system-info [OPTIONS]"
            echo ""
            echo "Options:"
            echo " --version Display version"
            echo " --uninstall Remove system info"
            echo " --nocolor Display output without color coding"
            echo " --help Display this help"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for more information."
            exit 1
            ;;
    esac
done

# Output header with version information
echo -e "${BOLD}${CYAN}System Info ${version}:${RESET}"
echo "------------"

echo "OS:      $(grep PRETTY_NAME /etc/os-release | cut -d '=' -f2- | tr -d '\"')"
echo "Kernel:  $(uname -r)"
echo "Hostname: $(hostname)"
echo "Uptime:   $(uptime -p)"

if dmidecode -s system-product-name | grep -qiE "virtual|vmware|kvm|qemu"; then
    echo "System Type: Virtual Machine"
else
    echo "System Type: Physical"
fi

echo -e "${BOLD}Network Interfaces:${RESET}"
ip -o -4 addr show | awk '{print "  - " $2 ": " $4}'

CPU=$(grep -m1 "model name" /proc/cpuinfo | cut -d ':' -f2- | xargs)
echo "CPU:      $CPU"
echo "Cores:    $(nproc --all)"
echo "Threads:  $(lscpu | awk '/^CPU\(s\):/ {print $2}')"

TOTAL_RAM=$(dmidecode -t memory | awk '
/Size: [0-9]+ [MG]B/ {
    if ($2 == "No") next
    if ($3 == "MB") sum += $2
    if ($3 == "GB") sum += $2 * 1024
}
END { printf "%.1f GB", sum / 1024 }')
echo "Total RAM: $TOTAL_RAM"

echo -e "${BOLD}${YELLOW}RAM Module:${RESET}"
dmidecode -t memory | awk '
/Memory Device/,/^$/ {
    if ($0 ~ /Size:/ && $2 != "No") size=$2 " " $3
    if ($0 ~ /Type:/ && $1 == "Type:") type=$2
    if ($0 ~ /Part Number:/) {
        sub(/^\s+/, "", $0)
        split($0, a, ": ")
        part=a[2]
    }
    if (size != "" && type != "" && part != "") {
        printf "  - %s %s - %s\n", size, type, part
        size=""; type=""; part=""
    }
}'

echo -e "${BOLD}${CYAN}SMART Status:${RESET}"
for disk in $(lsblk -dn -o NAME,TYPE | awk '/disk/{print $1}'); do
    DEVICE="/dev/$disk"
    SMART_OUTPUT=$(smartctl -H -d auto "$DEVICE" 2>/dev/null)
    STATUS=$(echo "$SMART_OUTPUT" | grep -Ei "overall-health|health status" | awk -F: '{print $2}' | xargs)
    if [[ -z "$STATUS" ]]; then
        echo "  - $DEVICE: ❓ No status detected"
        echo "DEBUG: $SMART_OUTPUT"
        continue
    fi
    echo "  - $DEVICE: $STATUS"
done

echo -e "${BOLD}${YELLOW}Disk(s):${RESET}"
lsblk -d -o NAME,MODEL,SIZE | grep -iE 'sd|nvme' | awk '{printf "  - /dev/%s: %s - %s\n", $1, $2, $3}'

echo -e "${BOLD}${MAGENTA}RAID Status:${RESET}"
if grep -q "^md" /proc/mdstat; then
    grep "^md" /proc/mdstat | while read -r line; do
        RAID_NAME=$(echo "$line" | awk '{print $1}')
        DETAIL=$(mdadm --detail "/dev/$RAID_NAME" | grep "State :" | xargs)
        echo "  - Software-RAID (mdadm): $RAID_NAME : $DETAIL"
    done
else
    echo "  - No software RAID (mdadm) detected
fi

if command -v zpool &>/dev/null; then
    ZPOOL_LIST=$(zpool list -H -o name)
    if [[ -n "$ZPOOL_LIST" ]]; then
        for pool in $ZPOOL_LIST; do
            STATUS=$(zpool status -x "$pool")
            echo "  - ZFS: $STATUS"
        done
    else
        echo " - No ZFS pool found"
    fi
else
    echo " - zfsutils-linux not installed"
fi
EOF

# Make the system-info script executable
chmod +x "$TARGET"
echo "Installation complete. system-info is now available at $TARGET."

# Question: Should system-info be executed directly?
read -p "Do you want to run system-info now? (y/n): " run_answer
if [[ "$run_answer" =~ ^[Yy]$ ]]; then
    echo "Start system-info..."
    "$TARGET"
else
    echo "Execution aborted. You can start system-info later via '$TARGET'."
fi
