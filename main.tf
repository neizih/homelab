  provider "aws" {
    region = "us-east-1"   # CHANGE to your aws configure region
  }

  data "aws_ami" "debian" {
    most_recent = true
    owners      = ["136693071363"]
    filter {
      name   = "name"
      values = ["debian-12-amd64-*"]
    }
  }

  resource "aws_key_pair" "me" {
    key_name   = "homelab-key"
    public_key = file("~/.ssh/id_ed25519.pub")   # CHANGE to your .pub filename
  }

  resource "aws_security_group" "web" {
    name        = "homelab-web"
    description = "Allow SSH and app traffic"

    ingress {
      description = "SSH"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
    ingress {
      description = "App"
      from_port   = 8000
      to_port     = 8000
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

  resource "aws_instance" "app" {
    ami                    = data.aws_ami.debian.id
    instance_type          = "t3.micro"
    key_name               = aws_key_pair.me.key_name
    vpc_security_group_ids = [aws_security_group.web.id]

    user_data                   = file("${path.module}/setup.sh")
    user_data_replace_on_change = true
  
    tags = {
      Name = "homelab-app"
    }
  }

  output "public_ip" {
    value = aws_instance.app.public_ip
  }
