variable "compartment_id" {
  description = "OCI Compartment OCID"
  type        = string
  sensitive   = true
}

variable "subnet_id" {
  description = "OCI Subnet OCID"
  type        = string
}

variable "vm_name" {
  description = "VM display name"
  type        = string
}

variable "shape" {
  description = "Instance shape"
  type        = string
  default     = "VM.Standard.E2.1.Micro"
}

variable "ocpus" {
  description = "Number of OCPUs for flexible shapes (required when shape contains 'flex')"
  type        = number
  default     = null
  nullable    = true

  validation {
    condition     = var.ocpus == null || (var.ocpus >= 1 && var.ocpus <= 64)
    error_message = "OCPUs must be between 1 and 64"
  }
}

variable "memory_in_gbs" {
  description = "Memory in GB for flexible shapes (required when shape contains 'flex')"
  type        = number
  default     = null
  nullable    = true

  validation {
    condition     = var.memory_in_gbs == null || (var.memory_in_gbs >= 1 && var.memory_in_gbs <= 1024)
    error_message = "Memory must be between 1 and 1024 GB"
  }
}

variable "ad_number" {
  description = "Availability domain"
  type        = number
  default     = 1

  validation {
    condition     = var.ad_number >= 1 && var.ad_number <= 3
    error_message = "AD number must be 1, 2, or 3"
  }
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/oci_vm.pub"
}

variable "operating_system" {
  description = "OS family"
  type        = string
  default     = "Canonical Ubuntu"
}

variable "operating_system_version" {
  description = "OS version"
  type        = string
}

variable "nsg_ids" {
  description = "List of Network Security Group OCIDs"
  type        = list(string)
  default     = []
}

variable "assign_public_ip" {
  description = "Whether to assign public IP"
  type        = bool
  default     = false
}
