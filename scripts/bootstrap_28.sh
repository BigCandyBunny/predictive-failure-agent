#!/usr/bin/env bash
# Scripted continuation on the dev VM .28. Run from the repo root ON .28
# (after syncing/cloning the repo there). Idempotent-ish.
#
# Prereq: confirm infra/ansible/inventory.ini has the real host/user for .28.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$here"

echo "==> [1/2] Host setup via Ansible (Docker + Caddy host + hardening)"
( cd infra/ansible && ansible-playbook -i inventory.ini playbook.yml )

echo "==> [2/2] Bring up the app stack (FastAPI behind Caddy)"
[ -f .env ] || { echo "    missing .env — copy .env.example and fill it in"; exit 1; }
( cd deploy && docker compose up -d --build )

echo "==> Up. Check:  curl -s http://localhost/health"
