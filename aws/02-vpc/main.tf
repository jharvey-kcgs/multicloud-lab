terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-2"
}

resource "aws_vpc" "lab" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name    = "Lab-VPC"
    Project = "multicloud-lab"
  }
}
data "aws_availability_zones" "available" {
  state = "available"
}
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.lab.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name    = "Lab-Public"
    Project = "multicloud-lab"
  }
}
resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.lab.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = false

  tags = {
    Name    = "Lab-Private"
    Project = "multicloud-lab"
  }
}
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.lab.id

  tags = {
    Name    = "Lab-IGW"
    Project = "multicloud-lab"
  }
}
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = {
    Name    = "Lab-Public-RT"
    Project = "multicloud-lab"
  }
}
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}
resource "aws_security_group" "lab" {
  name        = "Lab-SG"
  description = "Allow My IP inbound rule"
  vpc_id      = aws_vpc.lab.id

  tags = {
    Name    = "Lab-ASG"
    Project = "multicloud-lab"
  }
}
resource "aws_vpc_security_group_ingress_rule" "ingress" {
  security_group_id = aws_security_group.lab.id

  cidr_ipv4   = var.my_ip
  from_port   = 22
  ip_protocol = "tcp"
  to_port     = 22
}
resource "aws_vpc_security_group_egress_rule" "egress" {
  security_group_id = aws_security_group.lab.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}
data "aws_ami" "al2023" {
  most_recent = true
  owners = ["amazon"]

  filter {
    name = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}
resource "aws_instance" "lab" {
  ami = data.aws_ami.al2023.id
  instance_type = "t3.micro"
  subnet_id = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.lab.id]

  tags = {
    Name = "Lab-EC2"
    Project = "multicloud-lab"
  }
  metadata_options {
    http_tokens = "required"
  }
}