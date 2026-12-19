
variable "aws_region" {
  description = "AWS region where the infrastructure will be deployed"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name used to identify project resources"
  type        = string
  default     = "tech-challenge-4"
}

variable "vpc_cidr" {
  description = "IP address range for the project VPC"
  type        = string
  default     = "10.0.0.0/16"
}
