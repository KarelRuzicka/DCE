variable "opennebula_endpoint" {
  description = "OpenNebula endpoint URL"
  default     = "https://nuada.zcu.cz/RPC2"
}

variable "opennebula_username" {
  description = "OpenNebula username"
  default     = "ruzickak"
}

variable "opennebula_token" {
  description = "OpenNebula token"
  default     = "NONE"
}

variable "public_ssh_key" {
    description = "SSH public key for VM access"

}

variable "vm_count" {
  description = "Number of VMs to create"
  default     = 1
}

variable "private_ssh_key_path" {
  description = "Path to the private SSH key file"
  default     = "/var/iac-dev-container-data/id_ecdsa"
}
