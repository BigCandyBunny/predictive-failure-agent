terraform {
  required_version = ">= 1.6"

  required_providers {
    # bpg/proxmox — the actively maintained provider (NOT telmate/proxmox).
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.60"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  insecure  = var.proxmox_insecure
}
