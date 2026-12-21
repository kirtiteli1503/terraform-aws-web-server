# Terraform AWS Web Server

Infrastructure as Code project: a small AWS network and a web server, created entirely with Terraform.

![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.10-7B42BC?logo=terraform)
![AWS](https://img.shields.io/badge/AWS-EC2%20%7C%20VPC-FF9900?logo=amazonaws)

## Architecture

```mermaid
flowchart LR
    U["Internet user"] -->|"HTTP port 80"| IGW["Internet Gateway"]
    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph PUB["Public subnet 10.0.1.0/24"]
            EC2["EC2 instance<br/>Amazon Linux 2023 + Nginx"]
        end
    end
    IGW --> EC2
    SG["Security group: only port 80 allowed in"] -.-> EC2
```

## What it creates

| Resource | Purpose |
|----------|---------|
| VPC + public subnet | Private network space on AWS |
| Internet gateway + route table | Lets the subnet reach the internet |
| Security group | Firewall: HTTP in, nothing else |
| EC2 instance | Web server; installs Nginx at first boot via `user_data` |

## Design decisions

- **No SSH port open.** Smaller attack surface; the server is configured entirely at boot.
- **IMDSv2 required** on the instance (blocks a common credential-theft technique).
- **Encrypted root disk.**
- **AMI looked up dynamically** (latest Amazon Linux 2023) instead of a hard-coded ID that goes stale.
- **Default tags** on every resource for cost tracking.
- **Provider and Terraform versions pinned**; `.terraform.lock.hcl` committed.
- **No NAT gateway** to keep the cost to a few cents per day.

## Prerequisites

- Terraform 1.10 or newer
- AWS CLI configured with an IAM user that has EC2 permissions (`aws configure`)
- Never commit keys, `*.tfstate`, or `*.tfvars` (all are in `.gitignore`)

## Usage

```bash
terraform init
terraform plan
terraform apply
# open the website_url output in a browser (wait about a minute for Nginx)
terraform destroy      # always clean up when finished
```

Settings can be overridden, for example:

```bash
terraform apply -var="region=us-east-1" -var="instance_type=t3.small"
```

## Cost

One small EC2 instance plus a public IPv4 address: roughly a few cents per day. Run `terraform destroy` after each session.

## Screenshots

(add: `terraform plan` summary, `terraform apply` output, the running website)

## Roadmap

- [x] Phase 1: VPC, subnet, security group, EC2
- [ ] Phase 2: remote state in S3 with native locking (`use_lockfile`)
- [ ] Phase 3: reusable modules, private subnets
- [ ] Phase 4: separate dev and prod environments
- [ ] Phase 5: deploy through GitHub Actions with OIDC (no stored keys)

## What I learned

(add your own notes and the problems you solved, for example Windows line endings breaking the boot script)
