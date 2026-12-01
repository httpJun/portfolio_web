variable "region" {
  type    = string
  default = "ap-northeast-2"
}

variable "github_repo" {
  description = "owner/name 형식의 GitHub 저장소"
  type        = string
  default     = "httpJun/portfolio_web"
}

variable "github_oidc_sub" {
  description = <<-EOT
    배포 역할을 맡을 수 있는 GitHub OIDC 토큰의 sub 클레임.
    이 계정은 불변 ID 형식(owner@id/repo@id)을 보내므로 저장소 이름이 바뀌거나 재생성돼도 신뢰가 넘어가지 않습니다.
  EOT
  type        = string
  default     = "repo:httpJun@105117336/portfolio_web@1478960423:ref:refs/heads/main"
}

variable "ssh_cidr" {
  description = "SSH(22) 접속을 허용할 내 IP. 집 IP가 바뀌면 이 값만 고쳐서 apply 하세요."
  type        = string
  default     = "183.96.45.130/32"
}

variable "instance_type" {
  type    = string
  default = "t4g.nano"
}

variable "key_name" {
  description = "EC2 키 페어 이름 (키 페어 자체는 Terraform 으로 관리하지 않음)"
  type        = string
  default     = "portfolio-key"
}

variable "deploy_bucket_name" {
  type    = string
  default = "portfolio-web-deploy-7025f6"
}

variable "site_domain" {
  type    = string
  default = "junhui.13-209-214-185.nip.io"
}
