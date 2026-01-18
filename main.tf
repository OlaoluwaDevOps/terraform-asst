module "vpc" {
  source = "./modules/vpc"
}

module "public_subnet" {
  source     = "./modules/subnet"
  vpc_id     = module.vpc.vpc_id
  cidr_block = "10.0.1.0/24"
  az         = "eu-west-1a"
  name       = "PublicSubnet"
  public_ip  = true
}

module "private_subnet" {
  source     = "./modules/subnet"
  vpc_id     = module.vpc.vpc_id
  cidr_block = "10.0.2.0/24"
  az         = "eu-west-1a"
  name       = "PrivateSubnet"
  public_ip  = false
}

module "igw" {
  source = "./modules/igw"
  vpc_id = module.vpc.vpc_id
}

module "nat" {
  source           = "./modules/nat"
  public_subnet_id = module.public_subnet.subnet_id
}

module "route_tables" {
  source            = "./modules/route-table"
  vpc_id            = module.vpc.vpc_id
  igw_id            = module.igw.igw_id
  nat_id            = module.nat.nat_id
  public_subnet_id  = module.public_subnet.subnet_id
  private_subnet_id = module.private_subnet.subnet_id
}

module "security_groups" {
  source = "./modules/security-group"
  vpc_id = module.vpc.vpc_id
  my_ip  = var.my_ip
}

module "nacl" {
  source            = "./modules/nacl"
  vpc_id            = module.vpc.vpc_id
  public_subnet_id  = module.public_subnet.subnet_id
  private_subnet_id = module.private_subnet.subnet_id
}

module "ec2_public" {
  source    = "./modules/ec2"
  subnet_id = module.public_subnet.subnet_id
  sg_id     = module.security_groups.public_sg
  name      = "Public-EC2"
  key_name  = "etp"
  user_data = file("userdata/nginx.sh")
}

module "ec2_private" {
  source    = "./modules/ec2"
  subnet_id = module.private_subnet.subnet_id
  sg_id     = module.security_groups.private_sg
  name      = "Private-EC2"
  key_name  = "etp"
  user_data = file("userdata/postgres.sh")
}
