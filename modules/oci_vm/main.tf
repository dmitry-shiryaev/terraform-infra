# Get subnet details
data "oci_core_subnet" "subnet" {
  subnet_id = var.subnet_id
}

# Get availability domain
data "oci_identity_availability_domain" "ad" {
  compartment_id = var.compartment_id
  ad_number      = var.ad_number
}

# Get OS images
data "oci_core_images" "images" {
  compartment_id           = var.compartment_id
  operating_system         = var.operating_system
  operating_system_version = var.operating_system_version
  shape                    = var.shape
}

locals {
  # Determine if shape is flexible (contains "flex" case-insensitive)
  is_flex_shape = length(regexall("flex", lower(var.shape))) > 0

  safe_ocpus  = var.ocpus != null ? tostring(var.ocpus) : "null"
  safe_memory = var.memory_in_gbs != null ? tostring(var.memory_in_gbs) : "null"

  # Subnet information
  subnet_info = {
    id                 = data.oci_core_subnet.subnet.id
    name               = data.oci_core_subnet.subnet.display_name
    prohibit_public_ip = data.oci_core_subnet.subnet.prohibit_public_ip_on_vnic
  }

  image_id = (
    length(data.oci_core_images.images.images) > 0 ?
    data.oci_core_images.images.images[0].id :
    "INVALID_IMAGE"
  )
}

resource "oci_core_instance" "vm" {

  lifecycle {
    # Validate required parameters for flexible shapes
    precondition {
      condition = !local.is_flex_shape || (
        var.ocpus != null && var.memory_in_gbs != null
      )
      error_message = <<-EOT
        Flexible shape configuration error!
        For shape '${var.shape}', both ocpus and memory_in_gbs must be specified.
        Current values: ocpus=${local.safe_ocpus}, memory_in_gbs=${local.safe_memory}
      EOT
    }

    # Validate memory is multiple of OCPUs
    precondition {
      condition = !local.is_flex_shape || (
        var.memory_in_gbs % var.ocpus == 0
      )
      error_message = <<-EOT
        Invalid memory configuration for shape '${var.shape}'!
        Memory (${local.safe_memory}GB) must be a multiple of OCPUs (${local.safe_ocpus}).
      EOT
    }

    # Validate public IP compatibility with subnet
    precondition {
      condition     = !(var.assign_public_ip && local.subnet_info.prohibit_public_ip)
      error_message = <<-EOT
        ERROR: Cannot assign public IP to instance in a private subnet.
        - Instance name: ${var.vm_name}
        - Subnet ID: ${var.subnet_id}
        - Subnet name: ${local.subnet_info.name}
        - Subnet public IP allowed: ${!local.subnet_info.prohibit_public_ip}

        Resolution:
        1. Set assign_public_ip = false in your VM configuration, or
        2. Use a public subnet (where prohibit_public_ip_on_vnic = false)
      EOT
    }

    # Validate image exists
    precondition {
      condition     = local.image_id != "INVALID_IMAGE"
      error_message = <<-EOT
        No OS image found!
        OS: ${var.operating_system} ${var.operating_system_version}
        Shape: ${var.shape}

        Resolution:
        1. Check OS and version spelling
        2. Verify images exist in compartment
      EOT
    }

    # Validate public IP assignment
    postcondition {
      condition     = !var.assign_public_ip || (var.assign_public_ip && self.public_ip != "")
      error_message = "Instance should have a public IP when assign_public_ip is true"
    }
  }

  compartment_id      = var.compartment_id
  availability_domain = data.oci_identity_availability_domain.ad.name
  shape               = var.shape
  display_name        = var.vm_name

  source_details {
    source_type = "image"
    source_id   = local.image_id
  }

  create_vnic_details {
    subnet_id        = var.subnet_id
    assign_public_ip = var.assign_public_ip
    nsg_ids          = var.nsg_ids
  }

  # Conditionally create shape_config only for flexible shapes
  dynamic "shape_config" {
    for_each = local.is_flex_shape ? [1] : []
    content {
      ocpus         = var.ocpus
      memory_in_gbs = var.memory_in_gbs
    }
  }

  #  metadata = {
  #    ssh_authorized_keys = file(var.ssh_public_key_path)
  #  }
}
