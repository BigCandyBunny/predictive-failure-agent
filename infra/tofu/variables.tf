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
  type    = string
  default = "predictive-failure-agent"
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
  description = <<-EOT
    First three octets of the VM LAN; the host octet is derived from vm_id.
    A fact about the machine running tofu, not the code: when unset it is read
    from ~/.config/lan-prefix (one line, three octets). The repo is public; the
    prefix is not.
  EOT
  default     = null

  validation {
    condition     = var.subnet_prefix == null || trimspace(coalesce(var.subnet_prefix, " ")) == "" || can(regex("^\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}$", trimspace(var.subnet_prefix)))
    error_message = "subnet_prefix must be exactly three octets, like 192.0.2."
  }
}

variable "gateway" {
  type        = string
  description = "Default gateway for the VM. Defaults to <subnet_prefix>.1."
  default     = null
}

locals {
  # try(): with no file, `tofu validate` must still pass. On a plan, an absent,
  # empty or malformed prefix reaches the file() call whose "path" is the
  # instruction: HCL has no raise, and that error names the fix. There is no
  # fallback prefix, because the fallback was the real one.
  _subnet_prefix_given = trimspace(coalesce(var.subnet_prefix, " ")) != "" ? trimspace(var.subnet_prefix) : try(trimspace(file(pathexpand("~/.config/lan-prefix"))), "")
  subnet_prefix = (
    can(regex("^\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}$", local._subnet_prefix_given))
    ? local._subnet_prefix_given
    : file("[no usable LAN prefix] write exactly three octets to ~/.config/lan-prefix, or set TF_VAR_subnet_prefix")
  )
  gateway = coalesce(var.gateway, "${local.subnet_prefix}.1")
}
