# Reproducible provisioning of the PFA VM by cloning a cloud-init template.
# NOTE: VM 421 was cloned by hand, so this is not applied for the current dev VM —
# it documents how to recreate it and is the path the *next* project clones.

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
        # Static .21 on the 192.168.1.0/24 LAN (VMID 421, per the numbering scheme).
        address = "192.168.1.21/24"
        gateway = "192.168.1.1"
      }
    }

    user_account {
      username = "leif"
      keys     = var.ssh_public_keys
    }
  }
}
