# Home Network Security Audit

Final project: a security audit of a home network using a Lenovo ThinkCentre M800 running Ubuntu as an always-on audit and DNS server.

The written report is in [`docs/`](docs/index.html) and is published with GitHub Pages. The school server version of the report is [`docs/school.html`](docs/school.html).

## What's in this repo

| Path | What it does | Phase |
|---|---|---|
| `scripts/01-hardware-specs.sh` | Saves CPU, memory, drive and RAM-slot info | 1 |
| `scripts/02-server-setup.sh` | Updates Ubuntu, turns on SSH, turns off sleep | 2 |
| `scripts/03-install-tools.sh` | Installs nmap, Wireshark, tcpdump and git | 3 |
| `scripts/04-inventory.sh` | Finds every device, scans its ports, builds a device table | 4, 7 |
| `scripts/07-compare.sh` | Side-by-side table of the before and after scans | 7 |
| `netwatch/new-device-alert.sh` | Logs any device that isn't on the trusted list | 8 |
| `netwatch/install-netwatch.sh` | Installs the alert script and its 15-minute cron job | 8 |
| `scripts/sanitize.sh` | Makes a public-safe copy of the results | 9 |
| `docs/` | The GitHub Pages report | 9 |

## Running it on the school server (no sudo)

If you're doing the project on the school's Linux server instead of your own computer, use the scripts in [`school/`](school/README.md). They don't need `sudo` or nmap, and only test the server itself and `scanme.nmap.org`.

```bash
git clone git@github.com:BobbyDigital09/network-audit.git
cd network-audit
./school/run-all.sh
./school/install-port-watch.sh
```

## Running it on the ThinkCentre

```bash
sudo apt install -y git
git clone https://github.com/BobbyDigital09/network-audit.git
cd network-audit

./scripts/01-hardware-specs.sh
./scripts/02-server-setup.sh      # then reserve the printed IP in your router
./scripts/03-install-tools.sh     # then log out and back in
./scripts/04-inventory.sh before
```

Then:

1. **Pi-hole (Phase 5):** run `curl -sSL https://install.pi-hole.net | bash`, accept the defaults, set the router's DNS server to the ThinkCentre's IP, and let it run for a week.
2. **Traffic (Phase 6):** in the Pi-hole dashboard, open Query Log and filter by each of two devices.
3. **Hardening (Phase 7):** work through the checklist in the report, then run `./scripts/04-inventory.sh after` and `./scripts/07-compare.sh`.
4. **Alerts (Phase 8):** run `./netwatch/install-netwatch.sh`, then connect an untrusted device to test it.

The network range (like `192.168.1.0/24`) is detected automatically.

## Keeping personal info private

Raw scan results go in `results/raw/`. That folder is in `.gitignore`, so it is never committed.

Before committing results, list your Wi-Fi network names in a `.audit.env` file (also ignored by git), then run the scrubber:

```bash
echo 'WIFI_NAMES="MyWifi MyWifi-5G"' > .audit.env
./scripts/sanitize.sh
git add results/public && git commit -m "Add scan results" && git push
```

`sanitize.sh` writes a copy to `results/public/` with:

- **MAC addresses** shortened to the maker prefix, for example `A4:5E:60:XX:XX:XX`.
- **Public IP addresses** replaced with `x.x.x.x`. Private `192.168.x.x` addresses are kept.
- **Wi-Fi names**, your Linux username and this computer's hostname replaced.
- **Packet captures** (`.pcap`) removed.

## Publishing the report

GitHub Pages on a free account needs a **public** repo. When the report is ready, set this repo to public under Settings → General → Danger Zone. Then go to Settings → Pages and choose to publish from the `main` branch, `/docs` folder. The site will be at `https://bobbydigital09.github.io/network-audit/`.

> Only scan networks you own or have permission to test.
