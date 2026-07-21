#!/bin/bash
# Einmalig auf dem frisch bestellten Infomaniak-VPS ausfuehren (als root per SSH).
# Installiert Docker, Tailscale, klont das Repo, setzt Secrets, startet OpenClaw.
set -e

GITHUB_REPO_URL="https://github.com/Krisensicher/ki-agent-setup.git"
ANTHROPIC_API_KEY="__ANTHROPIC_API_KEY__"
OPENAI_API_KEY="__OPENAI_API_KEY__"
OPENROUTER_API_KEY="__OPENROUTER_API_KEY__"
TAILSCALE_AUTHKEY="__TAILSCALE_AUTHKEY__"   # leer lassen = spaeter manuell "tailscale up"

echo "== System aktualisieren =="
apt-get update -y && apt-get upgrade -y
apt-get install -y git curl ca-certificates ufw

echo "== Firewall: nur SSH offen, Rest nur ueber Tailscale =="
ufw allow 22/tcp
ufw allow in on tailscale0 || true
ufw --force enable

echo "== Tailscale installieren =="
curl -fsSL https://tailscale.com/install.sh | sh
if [ -n "$TAILSCALE_AUTHKEY" ] && [ "$TAILSCALE_AUTHKEY" != "__TAILSCALE_AUTHKEY__" ]; then
  tailscale up --authkey="$TAILSCALE_AUTHKEY" --hostname=agentur-server
else
  echo "Kein Tailscale-Authkey gesetzt - spaeter manuell 'tailscale up' ausfuehren."
fi

echo "== Docker installieren =="
curl -fsSL https://get.docker.com | sh
systemctl enable docker
systemctl start docker

echo "== Repo klonen =="
mkdir -p /opt/agentur
git clone "$GITHUB_REPO_URL" /opt/agentur/repo || (cd /opt/agentur/repo && git pull)

echo "== OpenClaw Runtime klonen =="
git clone https://github.com/openclaw/openclaw.git /opt/agentur/openclaw || (cd /opt/agentur/openclaw && git pull)

echo "== Secrets setzen =="
cat > /opt/agentur/openclaw/.env <<EOF
ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}
OPENAI_API_KEY=${OPENAI_API_KEY}
OPENROUTER_API_KEY=${OPENROUTER_API_KEY}
OPENCLAW_SANDBOX=true
EOF

echo "== Config und Vault verlinken =="
mkdir -p /root/.openclaw
ln -sf /opt/agentur/repo/config/openclaw.json5 /root/.openclaw/config.json5
ln -sf /opt/agentur/repo/vault /root/.openclaw/workspace

echo "== Naechtlicher Backup-Cronjob =="
cat > /opt/agentur/nightly-backup.sh <<'EOF'
#!/bin/bash
cd /opt/agentur/repo
git add -A
git commit -m "Automatisches Nacht-Backup $(date -u +%Y-%m-%dT%H:%M:%SZ)" || exit 0
git push
EOF
chmod +x /opt/agentur/nightly-backup.sh
(crontab -l 2>/dev/null; echo "0 3 * * * /opt/agentur/nightly-backup.sh") | crontab -

echo "== OpenClaw starten =="
cd /opt/agentur/openclaw
bash ./scripts/docker/setup.sh || true
docker compose up -d

echo "FERTIG. Gateway sollte in Kuerze unter http://<server-ip>:18789 erreichbar sein (oder ueber Tailscale, falls konfiguriert)."
