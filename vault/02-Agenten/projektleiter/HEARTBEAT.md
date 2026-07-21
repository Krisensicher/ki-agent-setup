# HEARTBEAT – Projektleiter

Ausführung: alle 30 Minuten (cron via OpenClaw)

Bei jedem Heartbeat:
1. Prüfe `vault/00-Inbox/` auf neue Auftraege oder Notizen.
2. Prüfe offene Projekte in `vault/01-Firmen/*/Projekte/*/status.md` auf Fortschritt.
3. Falls ein Coder-Task fertig markiert ist: uebergib an qa-grader.
4. Falls qa-grader ein Ergebnis freigegeben hat: verschiebe von `Review/` nach `Done/` und
   aktualisiere status.md.
5. Falls nichts zu tun ist: nichts tun, keine Kuenstliche Aktivitaet erzeugen.
