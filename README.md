# KI-Agentur Setup

Autonomes Multi-Agenten-System: Second Brain (Obsidian-Vault) + OpenClaw (Heartbeat/Runtime) +
spezialisierte Agenten-Rollen. Ziel: Agenten arbeiten wie eine kleine digitale Agentur,
auch ohne direkten Befehl, bis ein definiertes Ziel erreicht ist.

## Struktur

- `vault/` – Second Brain (Obsidian). Ordner pro Firma/Projekt, zentrale Wissensbasis.
  - `00-Inbox/` – unsortierter Eingang, Agenten legen hier neue Infos ab
  - `01-Firmen/<Firmenname>/Projekte/` und `/Wissen/` – pro Firma getrennter Kontext
  - `02-Agenten/<rolle>/` – Persona-Dateien pro Agent (SOUL.md, USER.md, IDENTITY.md)
  - `03-Rubriken/` – Prüfkriterien für den QA-Grader-Agenten
- `config/openclaw.json5` – Agenten-Definitionen, Modell-Routing (OpenRouter)
- `scripts/hetzner-cloud-init.yaml` – Cloud-Init für den Hetzner-Server (Docker + OpenClaw Setup, läuft automatisch beim ersten Boot)
- `.env.example` – benötigte Secrets (echte Werte NIE committen, liegen nur lokal/auf dem Server in `.env`)

## Start-Setup (Phase 1)

Wir starten bewusst mit 3 Agenten, bevor wir auf 7 skalieren:

1. **Projektleiter** (Orchestrator) – nimmt Aufträge entgegen, plant, delegiert, prüft Fortschritt
2. **Coder** – baut Websites/Code nach Konzept des Projektleiters
3. **QA-Grader** – prüft jedes Ergebnis gegen die Rubrik in `vault/03-Rubriken/`, bevor es freigegeben wird

Neue Arbeit landet zunächst im Ordner `Review/` (nicht live), bis der QA-Grader zuverlässig funktioniert.

## Deployment (Hetzner)

1. Hetzner-Cloud-Server erstellen (Ubuntu 24.04, mind. 4GB RAM empfohlen)
2. Beim Erstellen unter "Cloud-Init" den Inhalt von `scripts/hetzner-cloud-init.yaml` einfügen
3. Server erstellen – das Skript installiert Docker, klont dieses Repo, setzt die `.env` und startet OpenClaw automatisch
4. Nach ca. 5 Minuten: Gateway erreichbar unter `http://<server-ip>:18789`

## Benötigte Secrets (in `.env`, siehe `.env.example`)

- `ANTHROPIC_API_KEY`
- `OPENAI_API_KEY`
- `OPENROUTER_API_KEY`
- `GITHUB_TOKEN` (für Code-Deploys der Agenten)
- `VERCEL_TOKEN` (für Website-Deploys)
