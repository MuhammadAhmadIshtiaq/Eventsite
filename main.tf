# Eventsite - Terraform for AWS EC2
# Fixes from the old main.tf:
# - Region was "eu-north-1c" (an Availability Zone). Correct region: "eu-north-1".
# - Instance was t3.micro (too small for Jenkins + minikube + monitoring).
# - Jenkins / frontend / Prometheus / Grafana ports were missing.
# IMPORTANT: t3.large costs money. Stop/terminate the instance after the demo.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "instance_type" {
  description = "EC2 instance type (8 GB RAM minimum for Jenkins + minikube)"
  type        = string
  default     = "t3.large"
}

variable "key_name" {
  description = "Existing EC2 key pair name in this region - CHANGE THIS to your key pair"
  type        = string
  default     = "k8s"
}

variable "ami_id" {
  description = "Ubuntu 22.04/24.04 AMI ID in eu-north-1 - verify in AWS Console before apply"
  type        = string
  default     = "ami-048b204bd75ee6fdd"
}

provider "aws" {
  region = var.aws_region
}

resource "aws_security_group" "app_sg" {
  name        = "eventsite-devops-sg"
  description = "Eventsite DevOps: SSH, web, Jenkins, Kubernetes NodePorts, monitoring"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # For viva/demo only. Restrict to your IP in real use.
  }

  ingress {
    description = "HTTP / Docker Compose frontend"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Frontend 8080 and Jenkins 8085"
    from_port   = 8080
    to_port     = 8085
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SonarQube"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Kubernetes NodePorts: Grafana 30030, Frontend 30080, Prometheus 30090"
    from_port   = 30000
    to_port     = 30099
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app_server" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  root_block_device {
    volume_size = 35
    volume_type = "gp3"
  }

  user_data = <<-EOF
              #!/bin/bash
              set -e
              apt-get update -y
              apt-get install -y ca-certificates curl gnupg git
              curl -fsSL https://get.docker.com | sh
              systemctl start docker
              systemctl enable docker
              usermod -aG docker ubuntu
              EOF

  tags = {
    Name = "Eventsite-DevOps-Instance"
  }
}

output "instance_public_ip" {
  value = aws_instance.app_server.public_ip
}

output "jenkins_url" {
  value = "http://${aws_instance.app_server.public_ip}:8085"
}

output "frontend_url" {
  value = "http://${aws_instance.app_server.public_ip}:30080"
}

output "grafana_url" {
  value = "http://${aws_instance.app_server.public_ip}:30030"
}

output "prometheus_url" {
  value = "http://${aws_instance.app_server.public_ip}:30090"
}
