#!/bin/bash
# Security check of your own account and the server's SSH settings. No sudo needed.
source "$(dirname "$0")/common.sh"
perm() { stat -c '%A %a %n' "$1" 2>/dev/null || echo "missing: $1"; }
{
  section "Home folder permissions (750 or 700 keeps other students out)"
  perm "$HOME"

  section ".ssh permissions (folder should be 700, keys 600)"
  perm "$HOME/.ssh"
  for f in "$HOME"/.ssh/*; do [ -e "$f" ] && perm "$f"; done

  section "Files in my home folder that anyone can write to (should be none)"
  find "$HOME" -xdev -perm -o+w ! -type l 2>/dev/null | head -20
  echo "(end of list)"

  section "Files in my home folder that other users can read"
  find "$HOME" -xdev -maxdepth 2 -perm -o+r -type f ! -path '*/.git/*' 2>/dev/null | wc -l

  section "SSH server settings (if readable)"
  if [ -r /etc/ssh/sshd_config ]; then
      cat /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null \
        | grep -iE '^\s*(Port|PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|MaxAuthTries|X11Forwarding|AllowUsers|AllowGroups)\b' \
        || echo "No settings changed from the defaults"
  else
      echo "Not readable by students"
  fi

  section "SSH version"
  ssh -V 2>&1

  section "My last 10 logins"
  last -n 10 "$USER" 2>/dev/null | head -12 || echo "Not available"

  section "Password age for my account"
  chage -l "$USER" 2>/dev/null || echo "Not available without sudo"
} > "$OUT/account-audit.txt" 2>&1
cat "$OUT/account-audit.txt"
echo; echo "Saved to $OUT/account-audit.txt"
