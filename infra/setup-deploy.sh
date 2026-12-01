#!/usr/bin/env bash
# GitHub Actions → AWS (OIDC) → S3 → SSM → EC2 배포에 필요한 AWS 리소스를 만듭니다.
# 여러 번 실행해도 이미 있는 리소스는 건너뜁니다.
#
# 사용법:
#   BUCKET=portfolio-web-deploy-xxxxxx INSTANCE_ID=i-xxxx ./infra/setup-deploy.sh
set -euo pipefail

REGION="${REGION:-ap-northeast-2}"
REPO="${REPO:-httpJun/portfolio_web}"
BRANCH="${BRANCH:-main}"
# GitHub OIDC 토큰의 sub 클레임. 이 계정은 이름 대신 불변 ID 형식(owner@id/repo@id)을 보냅니다.
# 저장소 이름이 바뀌거나 같은 이름으로 다시 만들어져도 신뢰가 넘어가지 않아 더 안전합니다.
# 실제 값은 CloudTrail 의 AssumeRoleWithWebIdentity 이벤트 userName 에서 확인할 수 있습니다.
OIDC_SUB="${OIDC_SUB:-repo:httpJun@105117336/portfolio_web@1478960423:ref:refs/heads/${BRANCH}}"
: "${BUCKET:?BUCKET 환경 변수가 필요합니다}"
: "${INSTANCE_ID:?INSTANCE_ID 환경 변수가 필요합니다}"

EC2_ROLE="portfolio-web-ec2"
GHA_ROLE="portfolio-web-gha-deploy"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
OIDC_ARN="arn:aws:iam::${ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

log() { printf '\n\033[32m==>\033[0m %s\n' "$*"; }

# ---------------------------------------------------------------- 1. S3 bucket
log "S3 배포 버킷: $BUCKET"
if aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null; then
  echo "이미 있음"
else
  aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
    --create-bucket-configuration LocationConstraint="$REGION" >/dev/null
fi
aws s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

# ---------------------------------------------------------------- 2. GitHub OIDC provider
log "GitHub OIDC 공급자"
if aws iam get-open-id-connect-provider --open-id-connect-provider-arn "$OIDC_ARN" >/dev/null 2>&1; then
  echo "이미 있음 (재사용)"
else
  aws iam create-open-id-connect-provider --url https://token.actions.githubusercontent.com \
    --client-id-list sts.amazonaws.com >/dev/null
fi

# ---------------------------------------------------------------- 3. EC2 role (SSM + S3 read)
log "EC2 역할: $EC2_ROLE"
cat >"$TMP/ec2-trust.json" <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{ "Effect": "Allow", "Principal": { "Service": "ec2.amazonaws.com" }, "Action": "sts:AssumeRole" }]
}
EOF
cat >"$TMP/ec2-s3-read.json" <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    { "Effect": "Allow", "Action": "s3:ListBucket", "Resource": "arn:aws:s3:::${BUCKET}" },
    { "Effect": "Allow", "Action": "s3:GetObject",  "Resource": "arn:aws:s3:::${BUCKET}/site/*" }
  ]
}
EOF
aws iam get-role --role-name "$EC2_ROLE" >/dev/null 2>&1 ||
  aws iam create-role --role-name "$EC2_ROLE" --assume-role-policy-document "file://$TMP/ec2-trust.json" \
    --description "portfolio-web EC2: SSM agent + read deploy bucket" >/dev/null
aws iam attach-role-policy --role-name "$EC2_ROLE" \
  --policy-arn arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore
aws iam put-role-policy --role-name "$EC2_ROLE" --policy-name deploy-bucket-read \
  --policy-document "file://$TMP/ec2-s3-read.json"

if ! aws iam get-instance-profile --instance-profile-name "$EC2_ROLE" >/dev/null 2>&1; then
  aws iam create-instance-profile --instance-profile-name "$EC2_ROLE" >/dev/null
  aws iam add-role-to-instance-profile --instance-profile-name "$EC2_ROLE" --role-name "$EC2_ROLE"
  sleep 10 # IAM 전파 대기
fi

log "인스턴스 $INSTANCE_ID 에 역할 연결"
CURRENT="$(aws ec2 describe-iam-instance-profile-associations --region "$REGION" \
  --filters Name=instance-id,Values="$INSTANCE_ID" Name=state,Values=associated \
  --query 'IamInstanceProfileAssociations[0].IamInstanceProfile.Arn' --output text)"
if [[ "$CURRENT" == *"/$EC2_ROLE" ]]; then
  echo "이미 연결됨"
elif [[ "$CURRENT" == "None" ]]; then
  aws ec2 associate-iam-instance-profile --region "$REGION" --instance-id "$INSTANCE_ID" \
    --iam-instance-profile Name="$EC2_ROLE" >/dev/null
else
  echo "다른 프로파일($CURRENT)이 연결되어 있어 변경하지 않습니다." >&2; exit 1
fi

# ---------------------------------------------------------------- 4. GitHub Actions deploy role
log "GitHub Actions 배포 역할: $GHA_ROLE (신뢰: ${OIDC_SUB})"
cat >"$TMP/gha-trust.json" <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": { "Federated": "${OIDC_ARN}" },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
        "token.actions.githubusercontent.com:sub": "${OIDC_SUB}"
      }
    }
  }]
}
EOF
cat >"$TMP/gha-deploy.json" <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    { "Sid": "ListBucket", "Effect": "Allow", "Action": "s3:ListBucket", "Resource": "arn:aws:s3:::${BUCKET}" },
    { "Sid": "WriteSite", "Effect": "Allow", "Action": ["s3:PutObject", "s3:GetObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::${BUCKET}/site/*" },
    { "Sid": "RunDeployCommand", "Effect": "Allow", "Action": "ssm:SendCommand",
      "Resource": [
        "arn:aws:ssm:${REGION}::document/AWS-RunShellScript",
        "arn:aws:ec2:${REGION}:${ACCOUNT_ID}:instance/${INSTANCE_ID}"
      ] },
    { "Sid": "ReadCommandResult", "Effect": "Allow",
      "Action": ["ssm:GetCommandInvocation", "ssm:ListCommandInvocations"], "Resource": "*" }
  ]
}
EOF
if aws iam get-role --role-name "$GHA_ROLE" >/dev/null 2>&1; then
  aws iam update-assume-role-policy --role-name "$GHA_ROLE" --policy-document "file://$TMP/gha-trust.json"
else
  aws iam create-role --role-name "$GHA_ROLE" --assume-role-policy-document "file://$TMP/gha-trust.json" \
    --max-session-duration 3600 --description "GitHub Actions deploy for ${REPO}" >/dev/null
fi
aws iam put-role-policy --role-name "$GHA_ROLE" --policy-name deploy \
  --policy-document "file://$TMP/gha-deploy.json"

# ---------------------------------------------------------------- 결과
log "완료. GitHub 저장소 Settings → Secrets and variables → Actions → Variables 에 등록할 값:"
cat <<EOF
  AWS_ROLE_ARN  = arn:aws:iam::${ACCOUNT_ID}:role/${GHA_ROLE}
  DEPLOY_BUCKET = ${BUCKET}
  INSTANCE_ID   = ${INSTANCE_ID}
EOF
