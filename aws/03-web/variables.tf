variable "my_ip" {
  type        = string
  description = "My IP for restricting EC2 instances"
}
variable "vpc_cidr" {
  type        = string
  description = "CIDR Block for VPC creation"
}
variable "region" {
  type        = string
  description = "Region the Infrastructure will be deployed"
}
variable "instance_type" {
  type        = string
  description = "Instance Type for EC2 instance(s)"
}
variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block for public subnet under VPC"
}
variable "private_subnet_cidr" {
  type        = string
  description = "CIDR block for private subnet under VPC"
}
variable "project_tag" {
  type        = string
  description = "Tag for this Lab Walkthrough Project"
}