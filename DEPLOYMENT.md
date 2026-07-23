# Deployment Guide — Terraform + GitHub Actions

This **infrastructure repository** deploys the application from:

**https://github.com/EtienneFokou-E18560/interactive-resume**

It uses:

- **Terraform** — VPC, ALB, ECR, ECS, IAM
- **GitHub Actions** — open-source CI/CD in this repo
- **Docker** — builds the app from a checkout of the application repository

## Architecture

```text
interactive-resume-infra (this repo)
   │
   ├── GitHub Actions (OIDC)
   │      ├── checkout interactive-resume @ ref
   │      ├── docker build → ECR
   │      └── terraform apply → ECS
   │
   └── Terraform
          ├── VPC + ALB
          ├── ECS Fargate
          └── ECR + CloudWatch
```

## Prerequisites

- AWS account
- [Terraform](https://www.terraform.io/downloads) >= 1.6
- [AWS CLI](https://aws.amazon.com/cli/) configured locally for bootstrap
- GitHub repository: `EtienneFokou-E18560/interactive-resume-infra`

The application repository must keep `output: "standalone"` in `next.config.ts` for the Docker build to work.

## 1. Bootstrap remote state (one time)

```bash
cd terraform/bootstrap
cp terraform.tfvars.example terraform.tfvars

terraform init
terraform apply
```

Save outputs:

```bash
terraform output state_bucket_name
terraform output dynamodb_table_name
terraform output aws_account_id
```

## 2. Configure Terraform backend and variables

```bash
cd ../environments/prod
cp backend.hcl.example backend.hcl
cp terraform.tfvars.example terraform.tfvars
```

Edit both files with your bucket name, account ID, and settings. The `github_repository` variable must stay pointed at **this infra repo**:

```hcl
github_repository = "EtienneFokou-E18560/interactive-resume-infra"
```

Initialize:

```bash
terraform init -backend-config=backend.hcl
terraform apply
```

After apply:

```bash
terraform output github_actions_role_arn
terraform output ecr_repository_url
terraform output alb_dns_name
```

Set `next_public_site_url` in `terraform.tfvars` to your ALB URL (or custom domain) and re-apply.

## 3. Configure GitHub Actions (this repository)

In **interactive-resume-infra → Settings → Secrets and variables → Actions**:

### Secrets

| Name | Value |
|------|-------|
| `AWS_ROLE_ARN` | `terraform output github_actions_role_arn` |
| `RESEND_API_KEY` | Optional — contact form email delivery in the running app |

### Variables

| Name | Example |
|------|---------|
| `AWS_REGION` | `us-west-2` |
| `AWS_ACCOUNT_ID` | `123456789012` |
| `TF_STATE_BUCKET` | `interactive-resume-prod-tfstate-123456789012` |
| `TF_STATE_LOCK_TABLE` | `interactive-resume-prod-tf-locks` |
| `PROJECT_NAME` | `interactive-resume` |
| `APP_REPOSITORY` | `EtienneFokou-E18560/interactive-resume` |
| `APP_REF` | `main` |
| `ECR_REPOSITORY_NAME` | `interactive-resume-prod` |
| `ECR_REPOSITORY_URL` | `123456789012.dkr.ecr.us-west-2.amazonaws.com/interactive-resume-prod` |
| `NEXT_PUBLIC_SITE_URL` | `http://your-alb-dns.us-west-2.elb.amazonaws.com` |
| `CONTACT_EMAIL` | `etienne56@gmail.com` |

## 4. Deploy the application

### Option A — Manual deploy

```bash
gh workflow run deploy.yml -f app_ref=main
```

### Option B — Push to infra main

Any push to `main` in this repository runs the deploy workflow and builds the app at `APP_REF` (default `main`).

### Option C — Trigger from the app repo

See the optional `repository_dispatch` workflow in [README.md](./README.md).

## Workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `ci.yml` | PR + push | Terraform format check and validate |
| `terraform.yml` | `terraform/**` changes | Plan and apply infrastructure |
| `deploy.yml` | Push, manual, dispatch | Build app from `APP_REPOSITORY` and deploy to ECS |

## Local Docker test

Clone both repositories side by side:

```bash
git clone https://github.com/EtienneFokou-E18560/interactive-resume.git
git clone https://github.com/EtienneFokou-E18560/interactive-resume-infra.git

cd interactive-resume-infra
docker build \
  --build-arg NEXT_PUBLIC_SITE_URL=http://localhost:3000 \
  -t interactive-resume:local \
  ../interactive-resume
docker run --rm -p 3000:3000 interactive-resume:local
```

## HTTPS and custom domain (optional)

1. Request an ACM certificate in the ALB region
2. Set `acm_certificate_arn` in `terraform.tfvars`
3. Point DNS to the ALB
4. Update `NEXT_PUBLIC_SITE_URL` and redeploy

## Destroy infrastructure

```bash
cd terraform/environments/prod
terraform destroy

cd ../../bootstrap
terraform destroy
```

## Directory layout

```text
.
├── Dockerfile                 # Builds app from checkout at app/
├── DEPLOYMENT.md
├── README.md
├── .github/workflows/
└── terraform/
    ├── bootstrap/
    ├── environments/prod/
    └── modules/
```
