variable "tenancy_ocid" {
  description = "OCI Tenancy OCID"
  type        = string
  sensitive   = true
}

variable "user_ocid" {
  description = "OCI User OCID"
  type        = string
  sensitive   = true
}

variable "compartment_id" {
  description = "OCI Compartment OCID"
  type        = string
  sensitive   = true
}

variable "private_key_path" {
  description = "Path to OCI API private key"
  type        = string
  default     = "~/.oci/oci_api_key.pem"
}

variable "fingerprint" {
  description = "OCI API key fingerprint"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "OCI Region"
  type        = string
  default     = "ca-toronto-1"

  validation {
    condition     = contains(["ca-toronto-1"], var.region) # only one region available for free tier
    error_message = "Invalid region specified. Allowed regions: ca-toronto-1"
  }
}

variable "vms" {
  description = "Map of VM configurations"
  type = map(object({
    compartment_id           = optional(string)
    ad_number                = optional(number, 1)
    shape                    = optional(string)
    ocpus                    = optional(number, 1)
    memory_in_gbs            = optional(number, 4)
    assign_public_ip         = optional(bool, false)
    subnet_id                = optional(string)
    nsg_ids                  = optional(list(string), [])
    operating_system         = optional(string)
    operating_system_version = optional(string)
    ssh_public_key_path      = optional(string)
  }))
  default = {}
}
