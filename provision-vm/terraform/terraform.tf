# https://registry.terraform.io/providers/OpenNebula/opennebula/latest/docs

# Terraform provider dependency:
terraform {
  required_providers {
    opennebula = {
      source = "OpenNebula/opennebula"
      version = "~> 1.2"
    }
  }
}

#Terraform provider parameters definition:
provider "opennebula" {
  endpoint      = "${var.opennebula_endpoint}"
  username      = "${var.opennebula_username}"
  password      = "${var.opennebula_token}"
}

# Resource (OS image) definition:
# resource "opennebula_image" "os-image" {
#     name = "KIV-DCE Ubuntu Minimal 24.04"
#     datastore_id = 101 # The datastore ID where the image is stored (101 = nuada_pool)
#     persistent = false
#     path = "https://marketplace.opennebula.io/appliance/44077b30-f431-013c-b66a-7875a4a4f528/download/0"
#     permissions = "600"
# }

# Resource (VM) definition:
resource "opennebula_virtual_machine" "vmnode" {
  count = var.vm_count
  name = "vmnode-${count.index + 1}"
  description = "Main node VM"
  cpu = 1
  vcpu = 1
  memory = 2048
  permissions = "600"
  group = "users"

  context = {
    NETWORK  = "YES"
    HOSTNAME = "$NAME"
    SSH_PUBLIC_KEY = "${var.public_ssh_key}"
    # START_SCRIPT = "echo 'Wuz here :-)' >> /etc/my-message"
  }
  os {
    arch = "x86_64"
    boot = "disk0"
  }
  disk {
    image_id = 577 #opennebula_image.os-image.id
    target   = "vda"
    size     = 10000 # 10GB
  }
  graphics {
    listen = "0.0.0.0"
    type   = "vnc"
  }
# The Network Interface Controller is connected to 'vlan173' network (147.228.173.0/24) which has ID = 3
  nic {
    network_id = 3
  }

  connection {
    type = "ssh"
    user = "root"
    host = "${self.ip}"
    private_key = "${file(var.private_ssh_key_path)}"
  }

  # provisioner "file" {
  #   source = "myconfig.conf"
  #   destination = "/etc/myconfig.conf"
  # }

  provisioner "remote-exec" {
    inline = [
      "echo 'Provisioning via remote-exec...' > /etc/my-message",
    ]
  }


}

resource "local_file" "host_inventory" {
  content = templatefile("host-inventory.template", 
  {
    ip_list = opennebula_virtual_machine.vmnode.*.ip
    private_key_path = var.private_ssh_key_path
  })
  filename = "../ansible/inventory.yaml"
}


#### Outputs ####

output "vm_ips" {
  value = opennebula_virtual_machine.vmnode.*.ip
}
