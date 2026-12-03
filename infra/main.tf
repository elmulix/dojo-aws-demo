# AMI más reciente de Amazon Linux 2023 (x86_64)
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

# VPC por defecto de la cuenta: suficiente para el demo
data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "web" {
  name        = "dojo-web-sg"
  description = "HTTP publico para el demo del Dojo"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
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

resource "aws_instance" "dojo_web" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type # Nitro
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true
  user_data                   = templatefile("${path.module}/user_data.sh.tftpl", { reto = var.reto })
  user_data_replace_on_change = true

  # IMDSv2 obligatorio (buena práctica de seguridad)
  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "dojo-web"
    Reto = var.reto
  }
}
