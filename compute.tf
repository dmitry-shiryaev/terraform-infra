locals {
  nsg_ssh_web_access_ids = [
    oci_core_network_security_group.nsg_ssh_access.id,
    oci_core_network_security_group.nsg_web_access.id
  ]

  vms = merge({
    rocinante = {
      compartment_id           = var.compartment_id
      subnet_id                = oci_core_subnet.subnet.id
      nsg_ids                  = local.nsg_ssh_web_access_ids
      assign_public_ip         = true
      shape                    = "VM.Standard.E2.1.Micro"
      operating_system         = "Canonical Ubuntu"
      operating_system_version = "22.04"
    },
    torrent = {
      compartment_id           = var.compartment_id
      subnet_id                = oci_core_subnet.subnet.id
      nsg_ids                  = [oci_core_network_security_group.nsg_ssh_access.id]
      assign_public_ip         = true
      shape                    = "VM.Standard.E2.1.Micro"
      operating_system         = "Canonical Ubuntu"
      operating_system_version = "22.04"
    }
  }, var.vms)
}

module "virtual_machines" {
  source    = "./modules/oci_vm"
  providers = { oci = oci }

  for_each = local.vms

  vm_name                  = each.key
  compartment_id           = try(each.value.compartment_id, var.compartment_id)
  subnet_id                = try(each.value.subnet_id, oci_core_subnet.subnet.id)
  operating_system         = try(each.value.operating_system, "Canonical Ubuntu")
  operating_system_version = try(each.value.operating_system_version, "22.04") # Canonical Ubuntu OS family is module default
  nsg_ids                  = try(each.value.nsg_ids, [])
  assign_public_ip         = try(each.value.assign_public_ip, false)
}

output "vms_info" {
  description = "VMs names with their public IPs"
  value = {
    for name, vm in module.virtual_machines : name => {
      name      = vm.vm_info.name
      public_ip = vm.vm_info.public_ip
    }
  }
}
