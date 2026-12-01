# 콘솔 / CLI 로 먼저 만든 리소스를 Terraform 상태로 가져옵니다. (Terraform 1.5+ import 블록)
# 첫 apply 이후에는 이미 상태에 있으므로 이 파일은 아무 일도 하지 않습니다.

import {
  to = aws_security_group.web
  id = "sg-0f3575e3a3f905d50"
}
import {
  to = aws_vpc_security_group_ingress_rule.ssh
  id = "sgr-07c3f866ffc96b09a"
}
import {
  to = aws_vpc_security_group_ingress_rule.http
  id = "sgr-0c2e00bbfb0f6dc19"
}
import {
  to = aws_vpc_security_group_ingress_rule.https
  id = "sgr-08c0e29397b2a8d52"
}
import {
  to = aws_vpc_security_group_egress_rule.all
  id = "sgr-0d588127bc1d52d0a"
}
import {
  to = aws_instance.web
  id = "i-026269258d58ee23c"
}
import {
  to = aws_eip.web
  id = "eipalloc-08576334f8d9ad961"
}
import {
  to = aws_eip_association.web
  id = "eipassoc-0622df0f057eb8302"
}
import {
  to = aws_iam_role.ec2
  id = "portfolio-web-ec2"
}
import {
  to = aws_iam_role_policy_attachment.ec2_ssm
  id = "portfolio-web-ec2/arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
import {
  to = aws_iam_role_policy.ec2_deploy_read
  id = "portfolio-web-ec2:deploy-bucket-read"
}
import {
  to = aws_iam_instance_profile.ec2
  id = "portfolio-web-ec2"
}
import {
  to = aws_iam_role.gha_deploy
  id = "portfolio-web-gha-deploy"
}
import {
  to = aws_iam_role_policy.gha_deploy
  id = "portfolio-web-gha-deploy:deploy"
}
import {
  to = aws_s3_bucket.deploy
  id = "portfolio-web-deploy-7025f6"
}
import {
  to = aws_s3_bucket_public_access_block.deploy
  id = "portfolio-web-deploy-7025f6"
}
