# Lay AMI Amazon Linux 2023 moi nhat
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

module "vpc" {
  source              = "./modules/vpc"
  name                = "lab01"
  vpc_cidr            = "10.0.0.0/16"
  public_subnet_cidr  = "10.0.1.0/24"
  private_subnet_cidr = "10.0.2.0/24"
  az                  = var.az
}

module "security_group" {
  source = "./modules/security_group"
  name   = "lab01"
  vpc_id = module.vpc.vpc_id
  my_ip  = var.my_ip
}

module "public_ec2" {
  source                      = "./modules/ec2"
  name                        = "lab01-public-ec2"
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = module.vpc.public_subnet_id
  security_group_ids          = [module.security_group.public_sg_id]
  key_name                    = var.key_name
  associate_public_ip_address = true
}

module "private_ec2" {
  source                      = "./modules/ec2"
  name                        = "lab01-private-ec2"
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = module.vpc.private_subnet_id
  security_group_ids          = [module.security_group.private_sg_id]
  key_name                    = var.key_name
  associate_public_ip_address = false

  depends_on = [module.vpc] # doi NAT Gateway va route xong
}
