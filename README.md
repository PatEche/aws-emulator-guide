# AWS Local Emulator Lab

This repository contains guides, cheatsheets, and practical automation scripts for setting up and working with a local AWS emulator (`aws-emulator`) and AWS CLI without interacting with real cloud accounts.

## Repository Structure

```text
.
├── docs/
│   ├── configuracion-aws-emulator-local.md   # Step-by-step Docker & AWS CLI setup guide
│   └── aws-cli-cheatsheet.md                 # Quick reference commands for core AWS services
├── 01-s3/
│   └── create-bucket.ps1                     # Idempotent PowerShell script to create S3 buckets
├── 02-dynamodb/                              # (Planned) NoSQL tables & CRUD scripts
├── 03-iam-secrets/                           # (Planned) Roles, policies & Secrets Manager
├── 04-sqs-sns/                               # (Planned) Messaging & pub/sub patterns
├── 05-lambda/                                # (Planned) Event-driven serverless functions
├── 06-terraform/                             # (Planned) Infrastructure as Code (IaC) templates
└── .gitignore
```

## Prerequisites

* [Docker Desktop](https://docker.com)
* [AWS CLI v2](https://amazon.com)
* PowerShell 5.1+ or PowerShell 7 (`pwsh`)

## Quick Start

### 1. Start the Local Emulator Container
Run the emulator on port `4566` with a persistent Docker volume:

```powershell
\$port = 4566
docker run --rm --user root --memory=2g --memory-swap=2g -p "127.0.0.1:port:{port}" `
  -v "aws-emulator-data:/home/emulator/.aws/emulator" `
  aws-emulator -p \$port
```

### 2. Configure AWS CLI
Follow the detailed instructions in [`docs/configuracion-aws-emulator-local.md`](docs/configuracion-aws-emulator-local.md) to extract the generated credentials and local CA certificate (`ca.pem`), and configure your default profile (`endpoint_url = https://127.0.0.1:4566`).

### 3. Run Your First Script
Create an S3 bucket locally using the idempotent script in `01-s3/`:

```powershell
.\01-s3\create-bucket.ps1 -BucketName "bucket-01"
```

## Learning Roadmap

- [x] **Environment Setup:** Docker container, SSL certificate configuration, and isolated AWS CLI profile.
- [x] **Phase 1 - Storage (`01-s3`):** Bucket management, file transfers, and directory synchronization (`sync`).
- [ ] **Phase 2 - Database (`02-dynamodb`):** Table creation, partition/sort keys, and CRUD queries.
- [ ] **Phase 3 - Security (`03-iam-secrets`):** IAM roles, JSON policies, and Secrets Manager / SSM.
- [ ] **Phase 4 - Messaging (`04-sqs-sns`):** Standard queues, pub/sub topics, and fan-out integration.
- [ ] **Phase 5 - Serverless (`05-lambda`):** Packaging functions and triggering workflows from S3/SQS events.
- [ ] **Phase 6 - IaC (`06-terraform`):** Replicating the local stack declaratively with Terraform.

## Security Note

No real AWS credentials, `.pem` certificates, or state files are tracked in this repository. All endpoints target `https://127.0.0.1:4566` locally.
