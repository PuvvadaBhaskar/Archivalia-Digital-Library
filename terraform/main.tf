
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "allowed_cidr" {
  description = "Your public IP address with /32"
  type        = string
}

resource "aws_vpc" "archivalia" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "archivalia-vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.archivalia.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "archivalia-subnet"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.archivalia.id

  tags = {
    Name = "archivalia-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.archivalia.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "archivalia-route-table"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "archivalia" {
  name        = "archivalia-security-group"
  description = "Archivalia server access"
  vpc_id      = aws_vpc.archivalia.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  ingress {
    description = "Swagger demonstration"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "archivalia-sg"
  }
}

resource "aws_key_pair" "archivalia" {
  key_name   = "archivalia-key"
  public_key = file("${path.module}/archivalia-key.pub")
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name = "name"
    values = [
      "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
    ]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "archivalia" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "m7i-flex.large"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.archivalia.id]
  key_name                    = aws_key_pair.archivalia.key_name
  associate_public_ip_address = true

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_tokens = "required"
  }

  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name    = "archivalia-server"
    Project = "Archivalia"
  }
}

output "public_ip" {
  value = aws_instance.archivalia.public_ip
}

output "swagger_url" {
  value = "http://${aws_instance.archivalia.public_ip}:8080/swagger-ui.html"
}

output "https_swagger_url" {
  value = "https://archivalia.${replace(aws_instance.archivalia.public_ip, ".", "-")}.sslip.io/swagger-ui.html"
}

output "ssh_command" {
  value = "ssh -i archivalia-key ubuntu@${aws_instance.archivalia.public_ip}"
}
