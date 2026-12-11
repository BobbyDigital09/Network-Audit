# School server version (no sudo)

These scripts run on a shared school Linux server where you don't have `sudo`.
Instead of auditing a home network, they audit **the server itself** and your
own account on it, and only test ports on targets you're allowed to test:
the server itself (`localhost`) and `scanme.nmap.org`, which the Nmap project
runs for practice scans.

> Don't scan other machines on the school network unless your instructor says so.

| Script | What it does |
|---|---|
| `01-system-info.sh` | OS, kernel, CPU, memory, disk, uptime |
| `02-listening-ports.sh` | Which ports the server is listening on, and what service each one is |
| `03-account-audit.sh` | Permissions on your home folder and `.ssh`, SSH server settings, your recent logins |
| `04-port-check.sh` | Checks common ports on localhost and scanme.nmap.org (no nmap needed) |
| `install-port-watch.sh` | Adds a cron job, in your own crontab, that logs any change in the server's listening ports every 15 minutes |
| `run-all.sh` | Runs 01 to 04 and then the privacy scrubber |

Results go to `results/raw/school/`. Run `../scripts/sanitize.sh` (or `run-all.sh`)
before committing: it hides public IP addresses, your username and the server's name.
