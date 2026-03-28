# Kali Anonymous - Tor Anonymization Script

A comprehensive Kali Linux anonymization script that secures your system by routing all internet traffic through Tor while preventing data leaks.

**Version:** 1.5 (Improved)  
**Author:** Raffaele Forte, Perfected by keeganjk

---

## 📋 Overview

This script transforms your Kali Linux machine into a fully anonymized system by:
- Routing all traffic through Tor network
- Killing processes that could leak your identity
- Changing MAC address (network card identity)
- Changing system hostname
- Configuring firewall rules (iptables)
- Cleaning traces of activity (BleachBit)
- Logging all actions for audit trail

---

## ⚙️ Prerequisites

### Required Tools
The script automatically checks for these dependencies:
- `tor` - The Tor anonymity network
- `bleachbit` - Secure file deletion and overwriting
- `macchanger` - MAC address modification utility
- `iptables` - Linux firewall configuration
- `curl` - URL retrieval for IP checking

### Installation
```bash
sudo apt-get install tor bleachbit macchanger iptables curl
```

### Required Files
- `/etc/tor/torrc` - Tor configuration file (must be properly configured)
- `/etc/default/tor` - Tor service defaults
- `/etc/default/kali-anonymous` - Optional custom configuration

---

## � Installation Using setup.sh

The `setup.sh` script automates the entire installation process. Run it once to install and configure everything.

### Quick Installation
```bash
cd /path/to/dark
sudo ./setup.sh
```

### Step-by-Step Installation Process

The setup script performs the following steps automatically:

#### **Step 1: Display Banner & Check Root**
```
╔════════════════════════════════════════╗
║  ANONYMOUS SETUP FOR KALI LINUX       ║
║  Version 1.1 (Improved)               ║
╚════════════════════════════════════════╝
```
- Verifies the script is running with `sudo` (root privileges required)
- Exits if not running as root

#### **Step 2: Verify Required Files**
- Checks if `dark.sh` exists in current directory
- Checks if `kali-anonymous` configuration file exists
- Exits if any files are missing

#### **Step 3: Update Package List**
```bash
apt update
```
- Refreshes the package repository
- Ensures you have the latest package information
- Allows installation of the latest versions

#### **Step 4: Check and Install Dependencies**
Verifies and installs all required tools:

| Package | Purpose |
|---------|---------|
| `tor` | Anonymity network |
| `macchanger` | Change MAC address |
| `bleachbit` | Secure file deletion |
| `iptables` | Firewall configuration |
| `curl` | Download/check IP address |
| `git` | Update scripts from GitHub |

**Smart Installation:** Only installs packages that aren't already present. If a tool is already installed, it skips it (faster setup).

#### **Step 5: Configure Tor**
- **Checks:** If Tor is already configured, skips this step
- **Backup:** Creates `torrc.backup.<timestamp>` of original file
- **Configuration:** Adds these lines to `/etc/tor/torrc`:
  ```
  VirtualAddrNetwork 10.192.0.0/10
  TransPort 9040
  DNSPort 53
  AutomapHostsOnResolve 1
  ```

#### **Step 6: Configure Tor Daemon**
- **Checks:** If Tor daemon is already configured, skips this step
- **Backup:** Creates backup of `/etc/default/tor`
- **Configuration:** Adds `RUN_DAEMON="yes"` to enable Tor to run as a background service

#### **Step 7: Copy Files to System Locations**
- **Script Copy:** `dark.sh` → `/usr/sbin/anonymous`
- **Config Copy:** `kali-anonymous` → `/etc/default/kali-anonymous`
- **Creates directories** if they don't exist
- **Verifies** all copies were successful

#### **Step 8: Set File Permissions**
```bash
chmod 755 /usr/sbin/anonymous    # Executable by everyone
chmod 644 /etc/default/kali-anonymous  # Readable by everyone
```
- Ensures script is executable
- Ensures configuration is readable

#### **Step 9: Create Command Alias (Symlink)**
Creates a symbolic link so you can run `anonymous` command directly:
- Primary attempt: `/usr/local/sbin/anonymous` → `/usr/sbin/anonymous`
- Fallback: `/usr/bin/anonymous` → `/usr/sbin/anonymous`

This allows you to use simply `sudo anonymous start` instead of `sudo /usr/sbin/anonymous start`

#### **Step 10: Log Setup Complete & Show Usage**
- Records completion in `/var/log/anonymous-setup.log`
- Displays final instructions for using the tool

---

### What Gets Created/Modified

**Files Created:**
- `/var/log/anonymous-setup.log` - Installation log with timestamps
- `/etc/network/iptables.rules` - Saved firewall rules (when script runs)
- Symlink: `/usr/bin/anonymous` or `/usr/local/sbin/anonymous`

**Files Backed Up:**
- `/etc/tor/torrc.backup.<timestamp>` - Original Tor config
- `/etc/default/tor.backup.<timestamp>` - Original Tor defaults

**Files Copied:**
- `/usr/sbin/anonymous` - Main anonymization script
- `/etc/default/kali-anonymous` - Configuration template

---

### Error Handling

The setup script exits immediately if:
❌ Not running as root (`sudo` required)  
❌ Required files (`dark.sh`, `kali-anonymous`) not found  
❌ Internet connection fails (apt update fails)  
❌ Package installation fails  
❌ File copy operations fail  
❌ Permission changes fail  

All errors are logged to `/var/log/anonymous-setup.log`

---
### Setup Flow Diagram

```
START
  ↓
check_root()
  [Verify running as sudo]
  ↓
check_files()
  [Verify dark.sh and kali-anonymous exist]
  ↓
update_packages()
  [apt update]
  ↓
install_dependencies()
  [Check and install: tor, macchanger, bleachbit, iptables, curl, git]
  ├─ tor
  ├─ macchanger
  ├─ bleachbit
  ├─ iptables
  ├─ curl
  └─ git
  ↓
configure_tor()
  [Add VirtualAddrNetwork, TransPort, DNSPort, AutomapHostsOnResolve to /etc/tor/torrc]
  [Backup original if modifications needed]
  ↓
configure_tor_daemon()
  [Add RUN_DAEMON="yes" to /etc/default/tor]
  [Backup original if modifications needed]
  ↓
copy_files()
  ├─ dark.sh → /usr/sbin/anonymous
  └─ kali-anonymous → /etc/default/kali-anonymous
  ↓
set_permissions()
  ├─ chmod 755 /usr/sbin/anonymous
  └─ chmod 644 /etc/default/kali-anonymous
  ↓
create_symlink()
  [Create: /usr/bin/anonymous → /usr/sbin/anonymous]
  ↓
log_setup()
  [Record: "[SETUP COMPLETE] Anonymous tool installed successfully"]
  ↓
show_usage()
  [Display: Installation complete message and usage instructions]
  ↓
EXIT 0
```

---
## �🔧 Configuration

### Tor Setup
Add these lines to `/etc/tor/torrc`:
```
VirtualAddrNetwork 10.192.0.0/10
TransPort 9040
DNSPort 53
AutomapHostsOnResolve 1
```

Add to `/etc/default/tor`:
```
RUN_DAEMON="yes"
```

### Custom Configuration
Edit `/etc/default/kali-anonymous` to customize:
```bash
# Destinations NOT to route through Tor (local networks)
NON_TOR="192.168.0.0/16 172.16.0.0/12"

# Tor UID (usually debian-tor)
TOR_UID="debian-tor"

# Tor TransPort
TRANS_PORT="9040"

# Processes to kill on startup
TO_KILL="chrome dropbox firefox pidgin skype thunderbird xchat"

# BleachBit cleaners
BLEACHBIT_CLEANERS="bash.history system.cache system.clipboard system.custom system.recent_documents system.rotated_logs system.tmp system.trash"

# Overwrite files (true/false)
OVERWRITE="true"

# Default hostname to restore
REAL_HOSTNAME="kali"
```

---

## 🚀 Usage

### Basic Commands

#### Start Anonymous Mode
```bash
sudo ./dark.sh start
```

This will:
1. Check dependencies and Tor configuration
2. Stop network-manager
3. Kill specified processes
4. **(Optional)** Change MAC address
5. **(Optional)** Change hostname
6. **(Optional)** Route traffic through Tor
7. Start network-manager and Tor
8. Log the action

#### Stop Anonymous Mode
```bash
sudo ./dark.sh stop
```

This will:
1. Stop network-manager
2. Flush firewall rules
3. Restore previous iptables rules
4. Restart resolvconf
5. Kill processes again
6. **(Optional)** Change MAC address (permanent)
7. **(Optional)** Restore hostname
8. Start network-manager
9. **(Optional)** Run BleachBit to clean files
10. Log the action

#### Check Status
```bash
sudo ./dark.sh status
```

Displays:
- Current MAC addresses for all network interfaces
- Current hostname
- Current public IP address
- Tor connection status (ON/OFF)
- Exits with code 3 if Tor is not connected

#### Update Script
```bash
sudo ./dark.sh update
```

Downloads and installs the latest version from GitHub.

---

## 📚 How Each Component Works

### Core Functions

#### `check_root()`
Ensures the script runs with root privileges. Required for:
- Managing services
- Modifying network configurations
- Writing to system files

#### `check_dependencies()`
Verifies all required tools are installed. Exits with error message if any are missing.

#### `check_configs()`
Validates Tor configuration:
- Checks `/etc/default/tor` has `RUN_DAEMON="yes"`
- Checks `/etc/tor/torrc` has proper VirtualAddrNetwork, TransPort, DNSPort, and AutomapHostsOnResolve settings
- Exits if configuration is incomplete

#### `kill_process()`
Terminates specified processes to prevent identity leaks:
- Chrome/Firefox - Could store identifying cookies
- Dropbox/Skype - Services that authenticate with your real identity
- Thunderbird/Pidgin/XChat - Communication apps with account info
- Command: `killall -q $TO_KILL`

#### `clean_dhcp()`
Releases DHCP address to prevent ISP tracking:
```bash
dhclient -r                    # Release lease
rm -f /var/lib/dhcp/dhclient* # Clean DHCP cache
```

#### `change_hostname()`
Randomizes or sets the system hostname:
1. Records current hostname
2. Generates random hostname from dictionary (or uses provided one)
3. Updates `/etc/hostname`
4. Updates `/etc/hosts` file
5. Restarts hostname service
6. Updates X authority file (for GUI apps)
7. Kills avahi-daemon (prevents local network broadcasts)

#### `change_mac()`
Changes the MAC address (network card identity):
1. Lists available network interfaces
2. Prompts user to select interface
3. Brings interface down
4. Uses `macchanger` to randomize MAC address
5. Brings interface up
6. Shows new MAC address

#### `redirect_to_tor()`
The most critical function - transparently routes all traffic through Tor:

**Process:**
1. Checks if Tor is running (starts if needed)
2. Saves current iptables rules to `/etc/network/iptables.rules`
3. Flushes all existing firewall rules
4. Configures iptables to:
   - **Allow Tor process** to make direct connections
   - **Redirect DNS queries** (port 53) to Tor
   - **Bypass Tor** for local networks and loopback
   - **Redirect TCP traffic** to Tor's TransPort (9040)
   - **Allow established connections** to pass through

**iptables Rules Logic:**
```
1. Allow packets from Tor UID to bypass Tor (return)
2. Redirect UDP port 53 (DNS) to Tor
3. Return (don't route through Tor):
   - 192.168.0.0/16 (private network)
   - 172.16.0.0/12 (private network)
   - 127.0.0.0/9 and 127.128.0.0/10 (loopback)
4. Redirect TCP connections to Tor TransPort 9040
5. Accept established/related connections
6. Return (don't route through Tor):
   - 192.168.0.0/16
   - 172.16.0.0/12
   - 127.0.0.0/8
7. Allow Tor UID to make connections
8. Reject all other outbound traffic (default deny)
```

#### `do_bleachbit()`
Securely deletes temporary files with optional overwriting:
```bash
bleachbit -o -c $BLEACHBIT_CLEANERS  # -o = overwrite, -c = cleaners to use
```

Cleans:
- Bash history
- System cache
- Clipboard
- Custom files
- Recent documents
- Rotated logs
- Temporary files
- Trash bin

#### `log_event()`
Logs all major actions with timestamps:
```
[2026-03-28 14:23:45] [START] Initializing anonymous mode
[2026-03-28 14:23:52] [START] Anonymous mode activated
```

Stored in `/var/log/anonymous.log`

---

## 🔄 Workflow Diagram

### Start Sequence
```
start command
    ↓
check_root() - Verify sudo
    ↓
check_dependencies() - Verify tools installed
    ↓
check_configs() - Verify Tor configured
    ↓
warning() - Display disclaimer
    ↓
stop network-manager
    ↓
kill_process() - Kill leaky apps
    ↓
Ask: Change MAC? → change_mac()
    ↓
Ask: Change hostname? → change_hostname()
    ↓
Ask: Route through Tor? → redirect_to_tor()
    ↓
start network-manager & tor
    ↓
log_event() - Log completion
```

### Stop Sequence
```
stop command
    ↓
check_root()
    ↓
stop network-manager
    ↓
iptables_flush()
    ↓
Restore saved iptables rules
    ↓
start resolvconf
    ↓
kill_process() - Kill leaky apps again
    ↓
Ask: Change MAC? (permanent) → change_mac()
    ↓
Ask: Restore hostname? → change_hostname()
    ↓
start network-manager & tor
    ↓
Ask: Clean files? → do_bleachbit()
    ↓
log_event() - Log completion
```

---

## 📊 Traffic Flow

### Before Script
```
Your App → ISP → Internet
           ↓
         Logs your real IP
```

### After Script
```
Your App → iptables rules → Tor TransPort 9040 → Tor Network
           ↓                                        ↓
           Forced through Tor                   Anonymous Exit Node
                                                     ↓
                                                 Internet
```

---

## 🔒 Security Features

| Feature | Purpose |
|---------|---------|
| **MAC Address Change** | Hide network card identity from ISP |
| **Hostname Change** | Prevent local network identification |
| **Process Killing** | Prevent apps from revealing real identity |
| **DHCP Release** | Remove device from ISP lease logs |
| **iptables Rules** | Force all traffic through Tor |
| **DNS Redirection** | Prevent DNS leaks through ISP |
| **File Overwriting** | Destroy fragments of deleted files |
| **Logging** | Track when anonymity is enabled |

---

## ⚠️ Important Notes

1. **Root Required** - Script must run with `sudo`
2. **Tor Configuration** - Must be properly set up before running
3. **Performance** - Tor routing is slower than direct connection
4. **Behavioral Security** - Your behavior is the key to anonymity (don't log into personal accounts)
5. **Not Invincible** - Determined attackers can still identify you through:
   - Browser fingerprinting
   - JavaScript exploits
   - Bad personal habits
   - Running JavaScript in Tor Browser
6. **Virtual Machine** - MAC address changes don't work in VMs

---

## 🐛 Troubleshooting

### "Tor is not running"
- Check: `service tor status`
- Fix: `sudo service tor start` and configure `/etc/tor/torrc`

### "Missing required tools"
- Install dependencies: `sudo apt-get install tor bleachbit macchanger iptables curl`

### "iptables rules not applying"
- Ensure root: `id` should return `uid=0`
- Check Tor is running: `ps aux | grep tor`

### "Cannot connect to internet"
- Run: `sudo ./dark.sh stop` to restore normal routing
- Check network status: `ip addr show`

### "IP still shows as your real IP"
- Verify Tor is running: `service tor status`
- Check status: `sudo ./dark.sh status`
- May need to wait for Tor circuit to establish (1-3 minutes)

---

## 📝 Example Session

```bash
$ sudo ./dark.sh start

[i] Starting anonymous mode

 * Service network-manager already stopped
 * Killed processes to prevent leaks
Do you want to change the MAC address? [Y/n] > Y
Choose an interface:
------------------------
eth0
wlan0
>>> eth0

 * Service eth0 down
 * MAC address changed successfully
Do you want to change the local hostname? [Y/n] > Y
Type it or press Enter for a random one > 

 * DHCP address released
 * X authority file updated
 * Hostname changed to xylophone
Do you want to transparently route traffic through Tor? [Y/n] > Y

 * Service resolvconf already stopped
 * Modified resolv.conf to use Tor
 * Service network-manager already started
 * Service tor restarted

$ sudo ./dark.sh status

[i] Showing anonymous status

 * eth0 52:a4:d2:7f:8e:c1
 * Hostname xylophone
 * IP 185.220.101.15
 * Tor ON
```

---

## 📄 License

Improved version based on BackBox project.

---

## 🔗 Resources

- [Tor Project](https://www.torproject.org/)
- [Transparent Proxy Documentation](https://trac.torproject.org/projects/tor/wiki/doc/TransparentProxy)
- [GitHub Repository](https://github.com/keeganjk/kali-anonymous)
