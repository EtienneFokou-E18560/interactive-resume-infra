# Interactive Resume — Infrastructure

Terraform and GitHub Actions automation to deploy the [interactive-resume](https://github.com/EtienneFokou-E18560/interactive-resume) Next.js application to **AWS ECS Fargate**.

This repository is intentionally separate from the application code. The deploy pipeline checks out the app repository, builds a Docker image, pushes to ECR, and updates the ECS service.

## Repositories

| Repository | Purpose |
|------------|---------|
| [interactive-resume](https://github.com/EtienneFokou-E18560/interactive-resume) | Next.js resume application |
| **interactive-resume-infra** (this repo) | Terraform, Docker build, CI/CD |

## Stack

- **Terraform** — VPC, ALB, ECR, ECS Fargate, IAM (GitHub OIDC)
- **GitHub Actions** — validate, plan/apply infrastructure, build & deploy app
- **Docker** — production image built from the app repo checkout

## Quick start

See [DEPLOYMENT.md](./DEPLOYMENT.md) for the full bootstrap and GitHub configuration guide.

```bash
# 1. Bootstrap remote state
cd terraform/bootstrap && terraform init && terraform apply

# 2. Configure and apply production infrastructure
cd ../environments/prod
cp backend.hcl.example backend.hcl
cp terraform.tfvars.example terraform.tfvars
terraform init -backend-config=backend.hcl
terraform apply

# 3. Configure GitHub secrets/variables (see DEPLOYMENT.md)

# 4. Deploy the application
gh workflow run deploy.yml -f app_ref=main
```

## Workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `ci.yml` | PR + push | Terraform format check and validate |
| `terraform.yml` | Changes under `terraform/**` | Plan and apply AWS infrastructure |
| `deploy.yml` | Push, manual, or repository dispatch | Build app image from `APP_REPOSITORY` and roll out ECS |

## Trigger deploy from the app repo (optional)

Add this workflow to `interactive-resume` if you want app pushes to trigger a deployment here:

```yaml
name: Trigger Deploy

on:
  push:
    branches: [main]

jobs:
  dispatch:
    runs-on: ubuntu-latest
    steps:
      - uses: peter-evans/repository-dispatch@v3
        with:
          token: ${{ secrets.INFRA_DISPATCH_TOKEN }}
          repository: EtienneFokou-E18560/interactive-resume-infra
          event-type: deploy-app
          client-payload: '{"ref": "${{ github.ref_name }}"}'
```

Create a fine-grained PAT with `contents: read` on this repo and store it as `INFRA_DISPATCH_TOKEN` in the app repository secrets.

## License

MIT
