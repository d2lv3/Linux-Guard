# Linux Guard

**Linux Guard** is a small Bash-based, read-only security auditing helper for Linux.
It is designed for learning and for checking basic security settings on your own
computer.

## Features

- Identifies the Linux distribution and kernel.
- Checks whether UFW or firewalld appears to be active.
- Checks whether an SSH service is active.
- Lists a short view of listening TCP/UDP sockets.
- Provides distribution-aware update reminders.
- Displays basic information about local accounts and `/etc/shadow` permissions.
- Can save its output to a report file.

## Supported systems

- Kali Linux / Debian-based distributions
- Arch Linux / BlackArch and other Arch-based distributions
- Other Linux distributions (some checks may be unavailable)

## Requirements

- Bash
- Standard Linux utilities
- Optional: `ss` (usually provided by `iproute2`), `ufw`, `firewalld`, `systemctl`

## Installation

```bash
git clone https://github.com/YOUR-USERNAME/linux-guard.git
cd linux-guard
chmod +x src/linux-guard.sh
```

## Usage

Run the audit:

```bash
./src/linux-guard.sh
```

Save a report:

```bash
./src/linux-guard.sh --report reports/audit.txt
```

Show help:

```bash
./src/linux-guard.sh --help
```

## Safety

Linux Guard performs basic local checks and does not attempt exploitation,
password cracking, stealth, persistence, or remote scanning. It does not change
system settings. Review the script before running it, and only use it on systems
you own or are authorized to assess.

This tool is educational and is not a substitute for a professional security
audit.

## Roadmap

- [ ] Add optional JSON reports
- [ ] Add checks for disk encryption status
- [ ] Add clearer distro-specific update integrations
- [ ] Add automated shell linting

## License

MIT. See [LICENSE](LICENSE).
