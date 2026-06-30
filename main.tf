provider "aws" {
  region  = "us-east-2"
  profile = "CE"
}
resource "aws_instance" "imported_ec2" {
  ami                    = "ami-0772d6acfbccb1275"
  instance_type          = "t2.micro"
  subnet_id              = "subnet-03ad1c86ce3e536c7"
  vpc_security_group_ids = ["sg-0b0ab6c6ddeeeb2a1"]

  tags = {
    Name = "new-ec2"
  }
}

# Look up VPC created by infra-repo
data "aws_vpc" "infra_vpc" {
  filter {
    name   = "tag:Name"
    values = ["infra-vpc"]
  }
}

# Look up Subnet created by infra-repo
data "aws_subnet" "infra_subnet" {
  filter {
    name   = "tag:Name"
    values = ["infra-vpc-subnet"]
  }
  vpc_id = data.aws_vpc.infra_vpc.id
}

# Look up Security Group created by infra-repo
data "aws_security_group" "infra_sg" {
  filter {
    name   = "tag:Name"
    values = ["infra-sg"]
  }
  vpc_id = data.aws_vpc.infra_vpc.id
}

# Look up IAM instance profile created by infra-repo
data "aws_iam_instance_profile" "infra_profile" {
  name = "infra-ec2-role"
}

# Fetch latest AMI automatically
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# EC2 — only thing Project-C creates!
resource "aws_instance" "this" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnet.infra_subnet.id
  vpc_security_group_ids = [data.aws_security_group.infra_sg.id]
  iam_instance_profile   = data.aws_iam_instance_profile.infra_profile.name

  tags = {
    Name        = var.instance_name
    Environment = var.environment
  }
}
