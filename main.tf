terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1c"
}

resource "aws_security_group" "app_sg" {
  name        = "three-tier-app-sg"
  description = "Allow SSH and HTTP/app traffic"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 5000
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
  ami                    = "ami-048b204bd75ee6fdd" # Replace with a valid Ubuntu/Amazon Linux AMI in your region
  instance_type          = "t3.micro"
  key_name               = "k8s"
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              set -e
              apt-get update -y
              apt-get install -y ca-certificates curl gnupg git docker.io docker-compose-plugin
              systemctl start docker
              systemctl enable docker
              usermod -aG docker ubuntu

              cd /opt
              git clone https://github.com/MuhammadAhmadIshtiaq/Eventsite.git app
              cd app
              docker compose up -d --build
              EOF

  tags = {
    Name = "Automated-3Tier-Instance"
  }
}

output "instance_public_ip" {
  value = aws_instance.app_server.public_ip
}