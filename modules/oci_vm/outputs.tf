output "vm_info" {
  description = "Info about the created VM instance"
  value = {
    name        = oci_core_instance.vm.display_name
    public_ip   = oci_core_instance.vm.public_ip
    private_ip  = oci_core_instance.vm.private_ip
    id          = oci_core_instance.vm.id
    shape       = oci_core_instance.vm.shape
    ad          = oci_core_instance.vm.availability_domain
    subnet_name = local.subnet_info.name
    boot_volume = oci_core_instance.vm.boot_volume_id
  }
  #  sensitive = true
}
