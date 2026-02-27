# Test for the network module in Terraform

# This test checks if the network module can create a VPC with the expected properties.

module "network" {
  source = "../modules/network"

  vpc_cidr_block = "10.0.0.0/16"
  public_subnet_cidr_blocks = ["10.0.1.0/24"]
  private_subnet_cidr_blocks = ["10.0.2.0/24"]
}

# Test to ensure the VPC is created
resource "null_resource" "vpc_test" {
  provisioner "local-exec" {
    command = "echo 'Testing VPC creation'"
  }

  depends_on = [module.network]
}

# Check if the VPC exists
output "vpc_id" {
  value = module.network.vpc_id
}

# Validate the VPC CIDR block
resource "null_resource" "vpc_cidr_test" {
  provisioner "local-exec" {
    command = "if [ '${module.network.vpc_cidr_block}' != '10.0.0.0/16' ]; then echo 'VPC CIDR block is incorrect'; exit 1; fi"
  }

  depends_on = [module.network]
}