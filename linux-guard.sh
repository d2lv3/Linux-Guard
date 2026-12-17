#!/usr/bin/env bash
# Linux Guard - Basic local Linux security auditor
# Usage: ./linux-guard.sh [--report FILE]
set -u

REPORT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --report)
      [[ $# -ge 2 ]] || { echo "Missing filename after --report" >&2; exit 2; }
      REPORT="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: $0 [--report FILE]"
      exit 0 ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2 ;;
  esac
done

if [[ -n "$REPORT" ]]; then
  mkdir -p "$(dirname "$REPORT")" 2>/dev/null || true
  exec > >(tee "$REPORT") 2>&1
fi

command_exists() { command -v "$1" >/dev/null 2>&1; }
section() { printf '\n\033[1;36m== %s ==\033[0m\n' "$1"; }
ok()   { printf '[ OK ] %s\n' "$1"; }
warn() { printf '[WARN] %s\n' "$1"; }
info() { printf '[INFO] %s\n' "$1"; }

printf '\033[1;32m'
cat <<'BANNER'
 _     ___ _   _ _   _  ____
| |   |_ _| \ | | | | |/ ___|
| |    | ||  \| | | | | |  _
| |___ | || |\  | |_| | |_| |
|_____|___|_| \_|\___/ \____|
        LINUX SECURITY AUDITOR
BANNER
printf '\033[0m'
echo "Read-only checks. No settings will be changed."
echo "Date: $(date)"
echo "Host: $(hostname 2>/dev/null || echo unknown)"
echo "Kernel: $(uname -sr)"

section "Operating system"
if [[ -r /etc/os-release ]]; then
  . /etc/os-release
  info "${PRETTY_NAME:-Unknown Linux}"
else
  warn "Could not read /etc/os-release"
fi

section "Firewall"
if command_exists ufw; then
  ufw_status="$(ufw status 2>/dev/null | head -n 1)"
  if grep -qi "active" <<< "$ufw_status"; then ok "UFW is active: $ufw_status"
  else warn "UFW is not active (or status unavailable)"
  fi
elif command_exists firewall-cmd; then
  if firewall-cmd --state >/dev/null 2>&1; then
    ok "firewalld is running"
  else
    warn "firewalld is not running"
  fi
else
  warn "No supported firewall command (ufw/firewall-cmd) found"
fi

section "SSH service"
ssh_found=0
for svc in ssh sshd; do
  if command_exists systemctl && systemctl is-active --quiet "$svc" 2>/dev/null; then
    ok "Service $svc is active"
    ssh_found=1
  fi
done
if [[ "$ssh_found" -eq 0 ]]; then
  info "SSH service not detected as active (or systemd unavailable)"
fi

section "Listening network sockets"
if command_exists ss; then
  ss -tuln 2>/dev/null | head -n 12
else
  warn "'ss' command not found; install the iproute2 package"
fi

section "System updates (availability check)"
if command_exists checkupdates; then
  updates="$(checkupdates 2>/dev/null | head -n 10 || true)"
  [[ -n "$updates" ]] && printf '%s\n' "$updates" || ok "No pending updates reported by checkupdates"
elif command_exists apt; then
  info "Debian/Kali detected. Run 'sudo apt update' manually to refresh package metadata."
elif command_exists pacman; then
  info "Arch-based system detected. Run 'checkupdates' (from pacman-contrib) to check updates."
else
  info "Package manager not recognized; check updates using your distribution's package manager."
fi

section "Basic account and permission checks"
if [[ -r /etc/passwd ]]; then
  info "Local account entries: $(wc -l < /etc/passwd)"
fi
if [[ -e /etc/shadow ]]; then
  perms="$(stat -c '%a %U:%G' /etc/shadow 2>/dev/null || echo unknown)"
  info "/etc/shadow permissions: $perms"
  if [[ "$perms" == 640* || "$perms" == 600* ]]; then
    ok "/etc/shadow has a restrictive permission mode"
  else
    warn "Review /etc/shadow permissions; expected a restrictive mode such as 600 or 640"
  fi
else
  info "/etc/shadow not present or inaccessible"
fi

section "Automatic security reminders"
info "Use unique passwords and enable multi-factor authentication where available."
info "Keep the OS and applications updated."
info "Disable network services you do not need."
info "Only expose services you understand and intend to run."

printf '\nAudit complete. This is a basic checklist, not a full security assessment.\n'
