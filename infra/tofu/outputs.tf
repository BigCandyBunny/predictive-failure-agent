output "vm_id" {
  value       = proxmox_virtual_environment_vm.pfa.vm_id
  description = "VMID of the provisioned PFA VM."
}

output "vm_name" {
  value       = proxmox_virtual_environment_vm.pfa.name
  description = "Name of the provisioned PFA VM."
}

output "ipv4_address" {
  value       = proxmox_virtual_environment_vm.pfa.initialization[0].ip_config[0].ipv4[0].address
  description = "Configured static IPv4 (CIDR) — feed into the Ansible inventory."
}
