provider "aws" {
  region = "us-west-2"
}

# Get current AWS user
data "aws_caller_identity" "current_aws_id" {}

# Get your current public IPv4 address
data "http" "current_ipv4" {
  url = "https://icanhazip.com"
}

# Dynamically define local variables
locals {
  aws_user       = replace(split("/", data.aws_caller_identity.current_aws_id.arn)[1], ".", "-")
  az_count       = length(data.aws_availability_zones.available.names)
  public_subnets = [data.aws_subnet.public_subnet_1.id, data.aws_subnet.public_subnet_2.id, data.aws_subnet.public_subnet_3.id]
  ssh_dir        = pathexpand("~/.ssh") # Might need to update if running Terraform on Windows (not WSL)
  ssh_key_name   = "aws_${local.aws_user}_key"
}

# Generate SSH key
resource "tls_private_key" "aws_ssh_key" {
  algorithm = "ED25519"
}

resource "aws_key_pair" "generated_key" {
  key_name   = local.ssh_key_name
  public_key = tls_private_key.aws_ssh_key.public_key_openssh
}

# Save the SSH private and public keys to ~/.ssh
resource "local_file" "ssh_private_key" {
  filename        = "${local.ssh_dir}/${local.ssh_key_name}"
  file_permission = "0600"
  content         = tls_private_key.aws_ssh_key.private_key_openssh
}

resource "local_file" "ssh_public_key" {
  filename        = "${local.ssh_dir}/${local.ssh_key_name}.pub"
  file_permission = "0600"
  content         = tls_private_key.aws_ssh_key.public_key_openssh
}

resource "aws_db_instance" "mysql" {
  allocated_storage      = 10
  db_name                = "${replace(local.aws_user, "-", "")}ghost"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  username               = var.db_user
  password               = var.db_pass
  parameter_group_name   = "default.mysql8.0"
  skip_final_snapshot    = true
  db_subnet_group_name   = data.aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [data.aws_security_group.rds_sg.id]
  tags = {
    Name = local.aws_user
    Type = "database"
  }
}

# Create LB + Target Group (Module)
module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 10.5"

  load_balancer_type         = "application"
  name                       = "${local.aws_user}-app-alb"
  vpc_id                     = data.aws_vpc.vpc.id
  subnets                    = local.public_subnets
  enable_deletion_protection = false # This is required to delete load balancers using Terraform

  security_groups = [data.aws_security_group.alb_sg.id]

  target_groups = {
    app = {
      protocol    = "HTTP"
      port        = 80
      target_type = "instance"
      target_id   = aws_instance.app[0].id # Only adds the first app instance

      health_check = {
        path                = "/"
        matcher             = "200"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 3
        unhealthy_threshold = 3
      }
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_key = "app"
      }
    }
  }
}

# Add the remaining app instances to the load balancer target group
resource "aws_lb_target_group_attachment" "app" {
  for_each = {
    for idx, instance in slice(aws_instance.app, 1, length(aws_instance.app)) : # Skip the first EC2 instance since it's already in the target group.
    idx => instance.id
  }

  target_group_arn = module.alb.target_groups["app"].arn
  target_id        = each.value
  port             = 80
}

# Create Servers
resource "aws_instance" "app" {
  count                       = var.instance_count
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = local.public_subnets[count.index % local.az_count]
  associate_public_ip_address = true
  key_name                    = aws_key_pair.generated_key.key_name
  vpc_security_group_ids      = [data.aws_security_group.ec2_sg.id]
  availability_zone           = data.aws_availability_zones.available.names[count.index % local.az_count]

  tags = {
    Name    = local.aws_user
    Release = var.instance_name
    Type    = "web"
  }
}
