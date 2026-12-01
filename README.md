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

## 배포 (현재: 수동)

```bash
scp -i ~/Downloads/portfolio-key.pem site/* ubuntu@<EIP>:/tmp/
ssh -i ~/Downloads/portfolio-key.pem ubuntu@<EIP> \
  'sudo mv /tmp/index.html /tmp/project.css /tmp/project1.html /tmp/project2.html /var/www/portfolio/ && sudo chown -R www-data:www-data /var/www/portfolio'
```

## 로드맵

- [x] EC2 + nginx + Let's Encrypt 수동 배포
- [ ] GitHub Actions 자동 배포 (OIDC + SSM)
- [ ] Terraform으로 EC2 · 보안 그룹 · EIP 코드화
- [ ] CloudWatch 알람 · 가용성 체크 · EBS 스냅샷 정책
- [ ] 포트폴리오에 Project 03으로 정리
