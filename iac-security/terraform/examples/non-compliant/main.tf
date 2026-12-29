terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# The skip_* settings let this example be planned without an AWS account.
# Remove them in real projects.
provider "aws" {
  region                      = "us-east-1"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

# Violations: no public access block and no required tags.
resource "aws_s3_bucket" "logs" {
  bucket_prefix = "example-logs-"
}

resource "aws_security_group" "admin" {
  name_prefix = "example-admin-"
  description = "Administrative access"
}

# Violation: SSH is open to the internet.
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.admin.id
  description       = "SSH from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}
