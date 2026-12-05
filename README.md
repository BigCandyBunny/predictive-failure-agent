# Predictive Failure Agent — O&G Wells

Blueprint instantiation of the AIS-OS transferable reference architecture
(decision 2026-05-25): **OpenTofu → Ansible → Docker Compose + Caddy**, with a
reserved slot for a local model endpoint. This is Showcase #2 from
`AIS-OS/context/agentic_ai_energy.md` and the first rep for the
"consistently ship agentic apps" goal — clone it for the next four.

## What it does

Agentic loop: **perceive → reason → act**

1. **Perceive** — stream pressure / temperature / flow telemetry (3W dataset).
2. **Reason** — XGBoost / LightGBM model estimates remaining useful life (RUL).
3. **Act** — when RUL crosses a threshold, auto-create a prioritised CMMS work
   order (SAP PM / Maximo) with ETA.

## Layout

```
infra/tofu/      OpenTofu module — provisions the VM (bpg/proxmox); IP derived from VMID; day-0 cloud-init seed (ansible key + NOPASSWD sudo)
infra/ansible/   Ansible — base (git + ansible + zsh + Starship + hardening) + app_host (Docker + Caddy)
deploy/          docker-compose.yml + Caddyfile (app + reverse proxy + model slot)
src/pfa/         FastAPI service: api / data / models / agent
tests/           pytest smoke tests
data/            3W dataset lands here (git-ignored; see data/README.md)
scripts/         bootstrap_vm.sh (run on the VM) · sync-zshrc.sh (refresh .zshrc from AIS-OS references)
```

Layer boundaries (don't blur them): **Tofu provisions, Ansible configures,
Compose runs the app.** See `AIS-OS/decisions/log.md` (2026-05-25) for why.

> **Shell config is generated, not hand-edited.** `infra/ansible/roles/base/files/zshrc`
> is synced from the canonical `AIS-OS references/standard_zshrc.md` by
> `scripts/sync-zshrc.sh` (run on the MacMini). Edit the reference, re-run the script,
> commit. The committed copy is what deploys, so the blueprint stays self-contained.

## Local development

```bash
uv venv && source .venv/bin/activate    # or python -m venv
uv pip install -e ".[dev]"
cp .env.example .env                     # fill in CMMS + model endpoint
uvicorn pfa.main:app --reload            # http://127.0.0.1:8000/docs
ruff check . && pytest
```

## Continuing on the dev VM (aiec — 421 / <lan>.21)

This repo is built to be synced to the dev VM **aiec (`<lan>.21`, VMID 421)** and developed there.

1. Push this repo to its remote (or `rsync`/`git clone` onto the VM).
2. On the VM, run the host setup once: `cd infra/ansible && ansible-playbook -i inventory.ini playbook.yml`
   — `base` role: git + ansible + zsh + Starship + baseline hardening; `app_host` role: Docker + Compose plugin + Caddy host.
3. `cd deploy && docker compose up -d` — brings up the app behind Caddy.
4. See `scripts/bootstrap_vm.sh` for the scripted version.

> **Target VM:** hostname `aiec`, VMID `421`, `<lan>.21/24`, gateway `<lan>.1`,
> SSH user `leif` (zsh + Starship provisioned by the Ansible `base` role). Already wired into the Ansible inventory
> and Tofu vars; app deploys under `/home/leif/projects/predictive-failure-agent`.
>
> **LAN prefix:** `<lan>` is the LAN's first three octets, which this public repo does not carry.
> Tofu reads it from `~/.config/lan-prefix` (one line, e.g. `192.0.2`) unless `TF_VAR_subnet_prefix`
> is set; Ansible reads the same file unless `LAN_PREFIX` is set. Whichever machine runs them needs
> the file; without it they stop and say so.

> **Terminal font (client-side):** Starship's glyphs render in *your* terminal, not on the
> VM, so the VM itself needs no font. Install **JetBrains Mono Nerd Font** on the machine you
> connect from and select it there — Ghostty: `font-family = "JetBrainsMono Nerd Font"`;
> VS Code: `"terminal.integrated.fontFamily": "JetBrainsMono Nerd Font"`.

The `infra/tofu/` module documents how the VM *should* be reproducibly created
(cloud-init clone on Proxmox). It is **not** run for VM 421 since it was cloned by
hand — keep it current so the next project can `tofu apply` from scratch.

## Reserved, not built

Local LLM inference (Ollama / vLLM) is a **reserved slot** in
`deploy/docker-compose.yml` (commented `model` service), per the 2026-05-25
decision to defer dedicated inference hardware. Wire it in when the HW lands.
