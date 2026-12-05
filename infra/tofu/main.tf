# Reproducible provisioning of the PFA VM by cloning a cloud-init template.
# Day-0 only: shape the VM + seed identity/reachability/sudo via cloud-init so it
# boots Ansible-ready. Day-1 (git, ansible, zsh, Starship, Docker, hardening) is the
# Ansible base/app_host roles, NOT here.
# NOTE: VM 421 was cloned by hand, so this is not applied for the current dev VM —
# it documents how to recreate it and is the path the *next* project clones.

locals {
  # Numbering scheme: a VM's IP last octet = the last two digits of its VMID
  # (so 421 -> .21). Deriving it here makes VMID and IP impossible to drift.
  ip_last_octet = var.vm_id % 100
}

# Day-0 cloud-init user-data: the automation user + its key + passwordless sudo.
# Requires the snippet datastore to have the "Snippets" content type enabled.
resource "proxmox_virtual_environment_file" "day0_cloud_init" {
  content_type = "snippets"
  datastore_id = var.snippet_datastore
  node_name    = var.target_node

  source_raw {
    file_name = "${var.vm_name}-user-data.yaml"
    data = templatefile("${path.module}/cloud-init/user-data.yaml.tftpl", {
      deploy_user     = var.deploy_user
      ssh_public_keys = var.ssh_public_keys
    })
  }
}

resource "proxmox_virtual_environment_vm" "pfa" {
  name      = var.vm_name
  node_name = var.target_node
  vm_id     = var.vm_id

  clone {
    vm_id = var.template_id
    full  = true
  }

  cpu {
    cores = var.cores
    type  = "host"
  }

  memory {
    dedicated = var.memory_mb
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = var.disk_gb
  }

  agent {
    enabled = true
  }

  initialization {
    ip_config {
      ipv4 {
        # IP is DERIVED from vm_id per the numbering scheme (last two digits = octet),
        # so VMID and IP can never drift. 421 -> .21 on ${local.subnet_prefix}.0/24.
        address = "${local.subnet_prefix}.${local.ip_last_octet}/24"
        gateway = local.gateway
      }
    }

    # Day-0 seed: automation user + ansible key + passwordless sudo (snippet above).
    # Replaces the auto-generated user_account so NOPASSWD sudo is guaranteed.
    user_data_file_id = proxmox_virtual_environment_file.day0_cloud_init.id
  }
}
