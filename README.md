# junhui.sh — Cloud · DevOps Portfolio

한준희의 Cloud Infrastructure & DevOps Engineer 포트폴리오 사이트입니다.

🔗 **https://junhui.13-209-214-185.nip.io**

## 구성

| 구분 | 내용 |
|---|---|
| 호스팅 | AWS EC2 (Ubuntu 24.04, t4g.nano, ap-northeast-2) |
| 웹 서버 | nginx |
| HTTPS | Let's Encrypt (certbot, 자동 갱신) |
| 도메인 | nip.io (탄력적 IP 기반) |
| 프론트엔드 | 정적 HTML / CSS / Vanilla JS |

## 디렉터리 구조

```
.
├── .github/workflows/
│   └── deploy.yml        # main push → 자동 배포
├── infra/
│   └── setup-deploy.sh   # 배포용 AWS 리소스 생성 스크립트
├── site/                 # 서버의 /var/www/portfolio 에 배포되는 정적 파일
│   ├── index.html        # 메인 페이지 (내용은 하단 DATA 객체에서 수정)
│   ├── project1.html     # Project 01 — Movie Review DevOps 상세
│   ├── project2.html     # Project 02 — LLM 리뷰 의견 구조화 상세
│   └── project.css       # 상세 페이지 공통 스타일
└── README.md
```

## 로컬 미리보기

```bash
python3 -m http.server 8123 --directory site
```

→ http://localhost:8123

## 배포 (자동: GitHub Actions → OIDC → S3 → SSM)

`main` 브랜치의 `site/` 가 바뀌면 [deploy.yml](.github/workflows/deploy.yml) 이 자동으로 배포합니다.

```
git push ─▶ GitHub Actions
              │ ① OIDC 로 IAM 역할 Assume (장기 Access Key 없음, main 브랜치만 신뢰)
              ├─▶ ② S3 배포 버킷에 site/ 업로드 (퍼블릭 차단)
              ├─▶ ③ SSM Run Command ─▶ EC2: s3 sync → /var/www/portfolio
              └─▶ ④ 스모크 테스트 (HTTPS 200 + 내용 확인)
```

| 설계 포인트 | 이유 |
|---|---|
| OIDC + 단기 자격 증명 | GitHub 에 AWS 키를 저장하지 않음 |
| SSM Run Command | 배포에 SSH 키·22번 포트가 필요 없음 |
| 최소 권한 IAM | 배포 역할은 이 버킷의 `site/*` 와 이 인스턴스에만 명령 가능 |
| `--exact-timestamps` | 크기가 같은 수정(오타 한 글자)도 반영되도록 |
| `concurrency` | 배포가 동시에 겹치지 않도록 |

AWS 쪽 리소스(S3 버킷, EC2 역할, 배포 역할)는 [infra/setup-deploy.sh](infra/setup-deploy.sh) 로 생성합니다.
저장소 Settings → Variables 에 `AWS_ROLE_ARN`, `DEPLOY_BUCKET`, `INSTANCE_ID` 가 필요합니다.

## 로드맵

- [x] EC2 + nginx + Let's Encrypt 수동 배포
- [x] GitHub Actions 자동 배포 (OIDC + S3 + SSM)
- [ ] Terraform으로 EC2 · 보안 그룹 · EIP 코드화
- [ ] CloudWatch 알람 · 가용성 체크 · EBS 스냅샷 정책
- [ ] 포트폴리오에 Project 03으로 정리
