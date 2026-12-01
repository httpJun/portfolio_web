resource "aws_instance" "web" {
  ami                    = "ami-0f789545910c982a6" # Ubuntu 24.04 LTS arm64 (생성 당시)
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = "subnet-06e4adc9f7e03ef59"
  vpc_security_group_ids = [aws_security_group.web.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  metadata_options {
    http_tokens   = "required" # IMDSv2 만 허용
    http_endpoint = "enabled"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
  }

  # 비용 가드: unlimited 모드는 CPU 를 오래 쓰면 추가 요금이 붙을 수 있어 standard 로 고정
  credit_specification {
    cpu_credits = "standard"
  }

  tags = {
    Name = "portfolio-web"
  }

  lifecycle {
    prevent_destroy = true
    # AMI 가 새로 나와도 서버를 갈아엎지 않도록 무시 (OS 업그레이드는 별도 작업으로)
    ignore_changes = [ami, associate_public_ip_address]
  }
}

resource "aws_eip" "web" {
  domain = "vpc"

  tags = {
    Name = "portfolio-web-eip"
  }

  lifecycle {
    prevent_destroy = true # nip.io 주소와 인증서가 이 IP 에 묶여 있음
  }
}

resource "aws_eip_association" "web" {
  instance_id   = aws_instance.web.id
  allocation_id = aws_eip.web.id
}
