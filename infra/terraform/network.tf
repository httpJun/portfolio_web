data "aws_vpc" "default" {
  default = true
}

# 콘솔에서 만든 보안 그룹을 가져온 것입니다.
# name / description 을 바꾸면 보안 그룹이 새로 만들어지므로(교체) 원래 값을 그대로 둡니다.
resource "aws_security_group" "web" {
  name        = "launch-wizard-1"
  description = "launch-wizard-1 created 2026-12-01T04:18:44.826Z"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "portfolio-web-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.web.id
  description       = "SSH from admin IP only"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = var.ssh_cidr
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  description       = "HTTP (redirects to HTTPS, ACME challenge)"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.web.id
  description       = "HTTPS"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.web.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
