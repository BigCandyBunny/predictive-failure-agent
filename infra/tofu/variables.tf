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
  description = "Target VMID. Scheme: role range (1xx infra, 2xx Linux prod, 3xx Win prod, 4xx dev/test, 5xx LXC, 8xx passthrough, 80xx templates) + last two digits = IP last octet. PFA dev/test = 421 -> .21."
  default     = 421

  validation {
    condition     = var.vm_id >= 100 && var.vm_id <= 8099 && var.vm_id % 100 != 0
    error_message = "vm_id must be 100-8099 with non-zero last two digits (those become the IP's last octet, per the numbering scheme)."
  }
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
  description = "Public keys authorized for the day-0 user — must include the 'ansible' control-node key."
  default     = []
}

variable "deploy_user" {
  type        = string
  description = "Automation/login user seeded at day-0 (gets the ansible key + NOPASSWD sudo)."
  default     = "leif"
}

variable "snippet_datastore" {
  type        = string
  description = "Proxmox datastore with the 'Snippets' content type enabled (holds the cloud-init user-data)."
  default     = "local"
}

variable "subnet_prefix" {
  type        = string
  description = "First three octets of the VM LAN; the host octet is derived from vm_id."
  default     = "192.168.1"
}

variable "gateway" {
  type        = string
  description = "Default gateway for the VM."
  default     = "192.168.1.1"
}
