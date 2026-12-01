# GitHub Actions 가 올리고 EC2 가 내려받는 배포용 임시 저장소 (비공개)
resource "aws_s3_bucket" "deploy" {
  bucket = var.deploy_bucket_name
}

resource "aws_s3_bucket_public_access_block" "deploy" {
  bucket                  = aws_s3_bucket.deploy.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}
