terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  required_version = ">= 1.5.0"
}

provider "aws" {
  region  = var.aws_region
  profile = "terraform-lab"
}

resource "aws_vpc" "myvpc" {
  cidr_block = var.vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = var.vpc_name
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}

resource "aws_subnet" "mysubnet" {
  vpc_id                  = aws_vpc.myvpc.id
  cidr_block              = var.subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name        = "terraform-public-subnet"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}

resource "aws_internet_gateway" "myigw" {
  vpc_id = aws_vpc.myvpc.id

  tags = {
    Name        = "terraform-igw"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}

# Public Route Table
resource "aws_route_table" "myrt" {
  vpc_id = aws_vpc.myvpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myigw.id
  }

  tags = {
    Name        = "terraform-public-rt"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}

# Public Route Table Association
resource "aws_route_table_association" "public_association" {
  subnet_id      = aws_subnet.mysubnet.id
  route_table_id = aws_route_table.myrt.id
}

# EC2 Security Group
resource "aws_security_group" "mysg" {
  name        = "terraform-web-sg"
  description = "Allow SSH and HTTP traffic"
  vpc_id      = aws_vpc.myvpc.id

  # SSH access from administrator IP only
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  # HTTP access
  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound access
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "terraform-web-sg"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}

# Find latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

resource "aws_instance" "myec2" {
  ami           = "ami-0ef46b6cf044a28ae"
  instance_type = var.instance_type

  subnet_id = aws_subnet.mysubnet.id

  vpc_security_group_ids = [
    aws_security_group.mysg.id
  ]

  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y httpd

    systemctl enable httpd
    systemctl start httpd

    echo "<html>
    <head><title>Terraform VPC Lab</title></head>
    <body>
      <h1>Successfully deployed using Terraform!</h1>
      <h2>Amazon Linux 2023 + Apache</h2>
      <p>Managed by Terraform</p>
    </body>
    </html>" > /var/www/html/index.html
  EOF

  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name        = "Terraform-EC2"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}