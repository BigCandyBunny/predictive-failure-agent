# Reproducible provisioning of the PFA VM by cloning a cloud-init template.
# NOTE: .28 already exists, so this is not applied for the current dev VM — it
# documents how to recreate it and is the path the *next* project clones.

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
        # Static .28 on the internal subnet. Confirm the subnet before apply —
        # internal addressing was not verified (.15 absent from 192.168.1.0/24).
        address = "192.168.1.28/24"
        gateway = "192.168.1.1"
      }
    }

    user_account {
      username = "leif"
      keys     = var.ssh_public_keys
    }
  }
}
