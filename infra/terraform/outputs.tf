output "site_url" {
  value = "https://${var.site_domain}"
}

output "public_ip" {
  value = aws_eip.web.public_ip
}

# 아래 세 값은 GitHub 저장소 Variables (AWS_ROLE_ARN / DEPLOY_BUCKET / INSTANCE_ID) 와 같아야 합니다.
output "github_variables" {
  value = {
    AWS_ROLE_ARN  = aws_iam_role.gha_deploy.arn
    DEPLOY_BUCKET = aws_s3_bucket.deploy.bucket
    INSTANCE_ID   = aws_instance.web.id
  }
}
