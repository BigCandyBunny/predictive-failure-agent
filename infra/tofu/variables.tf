variable "proxmox_endpoint" {
  type        = string
  description = "Proxmox API endpoint, e.g. https://proxmox.internal:8006/"
}

variable "proxmox_api_token" {
  type        = string
  description = "Proxmox API token in 'user@realm!tokenid=uuid' form."
  sensitive   = true
}

variable "proxmox_insecure" {
  type        = bool
  description = "Skip TLS verification (self-signed Proxmox cert)."
  default     = true
}

variable "target_node" {
  type        = string
  description = "Proxmox node to create the VM on."
  default     = "pve"
}

variable "template_id" {
  type        = number
  description = "VMID of the cloud-init Ubuntu template to clone."
}

variable "vm_name" {
  type        = string
  default     = "predictive-failure-agent"
}

variable "vm_id" {
  type        = number
  description = "Target VMID. PFA dev/test VM = 421 (4xx range; last two digits = IP octet .21)."
  default     = 421
}

variable "cores" {
  type    = number
  default = 4
}

variable "memory_mb" {
  type    = number
  default = 8192
}

variable "disk_gb" {
  type    = number
  default = 40
}

variable "ssh_public_keys" {
  type        = list(string)
  description = "Public keys injected via cloud-init for the deploy user."
  default     = []
}
