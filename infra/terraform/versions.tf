terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # 상태 파일은 버전 관리되는 비공개 S3 버킷에 저장하고, S3 네이티브 잠금(use_lockfile)으로 동시 실행을 막습니다.
  # 이 버킷은 Terraform 바깥에서 한 번만 만듭니다 (README 참고).
  backend "s3" {
    bucket       = "portfolio-web-tfstate-3a6a14"
    key          = "portfolio-web/terraform.tfstate"
    region       = "ap-northeast-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "portfolio-web"
      ManagedBy = "terraform"
      Repo      = var.github_repo
    }
  }
}
