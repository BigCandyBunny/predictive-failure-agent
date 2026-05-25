#!/usr/bin/env bash
# Scripted continuation on the PFA dev VM (421 / 192.168.1.21). Run from the repo
# root ON the VM (after syncing/cloning the repo there). Idempotent-ish.
#
# Prereq: infra/ansible/inventory.ini host/user are set (VMID 421, .21, user leif).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$here"

echo "==> [1/2] Host setup via Ansible (Docker + Caddy host + hardening)"
( cd infra/ansible && ansible-playbook -i inventory.ini playbook.yml )

echo "==> [2/2] Bring up the app stack (FastAPI behind Caddy)"
[ -f .env ] || { echo "    missing .env — copy .env.example and fill it in"; exit 1; }
( cd deploy && docker compose up -d --build )

echo "==> Up. Check:  curl -s http://localhost/health"
