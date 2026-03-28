#!/bin/sh
# Setup script for Anonymous (Tor anonymization tool) on Kali Linux
# 
# This script installs and configures the anonymous tool for transparent
# Tor routing with automatic anonymity features.
#
# Version: 1.1 (Improved)

set -e  # Exit on any error

# Configuration
SETUP_LOG="/var/log/anonymous-setup.log"
TORRC_CONFIG_FILE="/etc/tor/torrc"
TOR_DEFAULT_FILE="/etc/default/tor"
SCRIPT_NAME="dark.sh"
INSTALL_DIR="/usr/sbin"
CONFIG_DIR="/etc/default"
TARGET_SCRIPT="$INSTALL_DIR/anonymous"
TARGET_CONFIG="$CONFIG_DIR/kali-anonymous"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Logging function
log_setup() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$SETUP_LOG" 2>/dev/null
}

# Error handler
error_exit() {
    echo "${RED}[!] ERROR: $1${NC}" >&2
    log_setup "[ERROR] $1"
    exit 1
}

# Success message
success_msg() {
    echo "${GREEN}[+] $1${NC}"
    log_setup "[SUCCESS] $1"
}

# Info message
info_msg() {
    echo "${YELLOW}[*] $1${NC}"
    log_setup "[INFO] $1"
}

# Check if running as root
check_root() {
    if [ "$(id -u)" -ne 0 ]; then
        error_exit "This setup script must run as root\nUsage: sudo ./setup.sh"
    fi
}

# Verify required files exist
check_files() {
    info_msg "Checking required files..."
    
    if [ ! -f "$SCRIPT_NAME" ]; then
        error_exit "File '$SCRIPT_NAME' not found in current directory"
    fi
    
    if [ ! -f "kali-anonymous" ]; then
        error_exit "File 'kali-anonymous' not found in current directory"
    fi
    
    success_msg "All required files found"
}

# Update package list
update_packages() {
    info_msg "Updating package list..."
    
    if ! apt update 2>/dev/null; then
        error_exit "Failed to update package list. Check your internet connection."
    fi
    
    success_msg "Package list updated"
}

# Check and install package if needed
install_if_missing() {
    local package="$1"
    local description="$2"
    
    if dpkg -l | grep -q "^ii  $package"; then
        success_msg "$description is already installed"
        return 0
    fi
    
    info_msg "Installing $description..."
    
    if ! apt install "$package" -y; then
        error_exit "Failed to install $package"
    fi
    
    success_msg "$description installed successfully"
}

# Install dependencies
install_dependencies() {
    echo ""
    info_msg "Checking and installing dependencies..."
    echo ""
    
    # Core dependencies
    install_if_missing "tor" "Tor"
    install_if_missing "macchanger" "MAC changer"
    install_if_missing "bleachbit" "BleachBit"
    install_if_missing "iptables" "iptables"
    install_if_missing "curl" "curl"
    install_if_missing "git" "git"
    
    success_msg "All dependencies installed/verified"
}

# Configure Tor
configure_tor() {
    echo ""
    info_msg "Configuring Tor..."
    
    # Check if Tor configuration already exists
    if grep -q "VirtualAddrNetwork 10.192.0.0/10" "$TORRC_CONFIG_FILE"; then
        success_msg "Tor is already configured"
        return 0
    fi
    
    # Backup original torrc
    if [ -f "$TORRC_CONFIG_FILE" ]; then
        cp "$TORRC_CONFIG_FILE" "$TORRC_CONFIG_FILE.backup.$(date +%s)"
        info_msg "Backed up original torrc"
    fi
    
    # Add Tor configuration
    cat >> "$TORRC_CONFIG_FILE" << 'EOF'

# Anonymous configuration for transparent Tor routing
VirtualAddrNetwork 10.192.0.0/10
TransPort 9040
DNSPort 53
AutomapHostsOnResolve 1
EOF
    
    success_msg "Tor configuration added to $TORRC_CONFIG_FILE"
}

# Configure Tor daemon
configure_tor_daemon() {
    echo ""
    info_msg "Configuring Tor daemon..."
    
    # Check if already configured
    if grep -q 'RUN_DAEMON="yes"' "$TOR_DEFAULT_FILE" 2>/dev/null; then
        success_msg "Tor daemon is already configured"
        return 0
    fi
    
    # Backup original
    if [ -f "$TOR_DEFAULT_FILE" ]; then
        cp "$TOR_DEFAULT_FILE" "$TOR_DEFAULT_FILE.backup.$(date +%s)"
        info_msg "Backed up original $TOR_DEFAULT_FILE"
    fi
    
    # Add configuration
    echo 'RUN_DAEMON="yes"' >> "$TOR_DEFAULT_FILE"
    
    success_msg "Tor daemon enabled"
}

# Copy files to system locations
copy_files() {
    echo ""
    info_msg "Copying script files to system locations..."
    
    # Copy main script
    if [ ! -d "$INSTALL_DIR" ]; then
        mkdir -p "$INSTALL_DIR"
    fi
    
    cp "$SCRIPT_NAME" "$TARGET_SCRIPT"
    
    if [ $? -ne 0 ]; then
        error_exit "Failed to copy script to $INSTALL_DIR"
    fi
    
    success_msg "Script copied to $TARGET_SCRIPT"
    
    # Copy configuration template
    if [ ! -d "$CONFIG_DIR" ]; then
        mkdir -p "$CONFIG_DIR"
    fi
    
    cp "kali-anonymous" "$TARGET_CONFIG"
    
    if [ $? -ne 0 ]; then
        error_exit "Failed to copy config to $CONFIG_DIR"
    fi
    
    success_msg "Configuration copied to $TARGET_CONFIG"
}

# Set file permissions
set_permissions() {
    echo ""
    info_msg "Setting file permissions..."
    
    chmod 755 "$TARGET_SCRIPT"
    chmod 644 "$TARGET_CONFIG"
    
    if [ $? -ne 0 ]; then
        error_exit "Failed to set file permissions"
    fi
    
    success_msg "File permissions set correctly"
}

# Create symbolic link for easier access
create_symlink() {
    echo ""
    info_msg "Creating command alias..."
    
    # Check if symlink already exists
    if [ -L "/usr/local/sbin/anonymous" ]; then
        rm "/usr/local/sbin/anonymous"
    fi
    
    ln -sf "$TARGET_SCRIPT" "/usr/local/sbin/anonymous" 2>/dev/null || \
    ln -sf "$TARGET_SCRIPT" "/usr/bin/anonymous" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        success_msg "Command alias created"
    else
        info_msg "Could not create symlink (non-fatal, you can run via full path)"
    fi
}

# Show usage instructions
show_usage() {
    echo ""
    echo "================================"
    echo "Setup Complete!"
    echo "================================"
    echo ""
    echo "You can now use the anonymous tool:"
    echo ""
    echo "  ${GREEN}sudo anonymous start${NC}    - Enable anonymous mode"
    echo "  ${GREEN}sudo anonymous stop${NC}     - Disable anonymous mode"
    echo "  ${GREEN}sudo anonymous status${NC}   - Check Tor connection status"
    echo "  ${GREEN}sudo anonymous update${NC}   - Update to latest version"
    echo ""
    echo "================================"
    echo "Important Notes:"
    echo "================================"
    echo ""
    echo "1. Always use 'sudo' - the script requires root access"
    echo "2. Configure Tor: Edit /etc/default/kali-anonymous"
    echo "3. Check logs: tail -f /var/log/anonymous.log"
    echo "4. Report bugs: https://github.com/keeganjk/kali-anonymous/issues"
    echo ""
    echo "You can now delete these setup files - they are no longer needed."
    echo "Keep update.sh if you want to update the tool later."
    echo ""
}

# Main setup flow
main() {
    echo ""
    echo "╔════════════════════════════════════════╗"
    echo "║  ANONYMOUS SETUP FOR KALI LINUX       ║"
    echo "║  Version 1.1 (Improved)               ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    
    check_root
    check_files
    update_packages
    install_dependencies
    configure_tor
    configure_tor_daemon
    copy_files
    set_permissions
    create_symlink
    
    log_setup "[SETUP COMPLETE] Anonymous tool installed successfully"
    
    show_usage
}

# Run main function
main
exit 0
