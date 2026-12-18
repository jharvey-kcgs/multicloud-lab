terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}

provider "aws" {
  region = var.region
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_vpc" "lab" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true

  tags = {
    Name    = "Lab-VPC"
    Project = var.project_tag
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.lab.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name    = "Lab-Public"
    Project = var.project_tag
  }
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.lab.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = false

  tags = {
    Name    = "Lab-Private"
    Project = var.project_tag
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.lab.id

  tags = {
    Name    = "Lab-IGW"
    Project = var.project_tag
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
    Project = var.project_tag
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "lab" {
  name        = "Lab-SG"
  description = "No Inbound Rules, Egress Only"
  vpc_id      = aws_vpc.lab.id

  tags = {
    Name    = "Lab-SG"
    Project = var.project_tag
  }
}

resource "aws_vpc_security_group_egress_rule" "egress" {
  security_group_id = aws_security_group.lab.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_instance" "lab" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.lab.id]
  user_data_replace_on_change = true
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name

  depends_on = [aws_route_table_association.public, aws_iam_role_policy.s3_rw_policy]

  tags = {
    Name    = "Lab-EC2"
    Project = var.project_tag
  }
  metadata_options {
    http_tokens = "required"
  }
  user_data = <<-EOF
              #!/bin/bash
              echo "Hostname: $(hostname) | Timestamp: $(date -u +"%Y-%m-%dT%H:%M:%SZ")" > /tmp/boot-info.txt
              echo "negative test" > /tmp/other.txt

              if aws s3 cp /tmp/other.txt s3://${aws_s3_bucket.lab.id}/other.txt 2>/dev/null; then
                echo "other.txt upload: allowed" >> /tmp/boot-info.txt
              else
                echo "other.txt upload: denied" >> /tmp/boot-info.txt
              fi

              aws s3 cp /tmp/boot-info.txt s3://${aws_s3_bucket.lab.id}/boot-info.txt
              EOF
}

resource "aws_s3_bucket" "lab" {
  bucket        = "jharvey-lab4-${random_id.suffix.hex}"
  force_destroy = true

  tags = {
    Name    = "Private S3"
    Project = var.project_tag
  }
}

resource "aws_s3_bucket_public_access_block" "private" {
  bucket = aws_s3_bucket.lab.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "lab" {
  bucket = aws_s3_bucket.lab.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_iam_role" "ec2_s3_role" {
  name = "ec2-s3-read-write-role"

  tags = {
    Name    = "RW Role"
    Project = var.project_tag
  }

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "s3_rw_policy" {
  name = "s3-specific-bucket-rw"
  role = aws_iam_role.ec2_s3_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.lab.arn}/boot-info.txt"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2-s3-instance-profile"
  role = aws_iam_role.ec2_s3_role.name

  tags = {
    Name    = "RW Instance for EC2"
    Project = var.project_tag
  }
}