data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  owners = ["099720109477"] # Canonical
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_db_subnet_group" "db_subnet_group" {
  name = "cs4880-mysql-subnet-group"
}

data "aws_security_group" "alb_sg" {
  filter {
    name   = "tag:Name"
    values = ["cs4880-alb-sg"]
  }
}

data "aws_security_group" "ec2_sg" {
  filter {
    name   = "tag:Name"
    values = ["cs4880-ec2-sg"]
  }
}

data "aws_security_group" "rds_sg" {
  filter {
    name   = "tag:Name"
    values = ["cs4880-rds-sg"]
  }
}

data "aws_subnet" "public_subnet_1" {
  cidr_block = "10.0.101.0/24"
}

data "aws_subnet" "public_subnet_2" {
  cidr_block = "10.0.102.0/24"
}

data "aws_subnet" "public_subnet_3" {
  cidr_block = "10.0.103.0/24"
}

data "aws_vpc" "vpc" {
  # id = "vpc-02b30cefbc2dd66cd"
  filter {
    name   = "tag:Name"
    values = ["cs4880-ghost-vpc"]
  }
}
