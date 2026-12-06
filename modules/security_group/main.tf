# SG cho Public EC2: chi cho SSH tu IP cua ban
resource "aws_security_group" "public" {
  name        = "${var.name}-public-ec2-sg"
  description = "SSH from my IP only"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-public-ec2-sg" }
}

# SG cho Private EC2: chi cho SSH tu Public EC2 (tham chieu SG)
resource "aws_security_group" "private" {
  name        = "${var.name}-private-ec2-sg"
  description = "SSH from Public EC2 SG only"
  vpc_id      = var.vpc_id

  ingress {
    description     = "SSH from Public EC2"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-private-ec2-sg" }
}
