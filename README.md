# CS4880 — Milestone 3 (Terraform + Ansible on AWS)

This repository contains the **Milestone 3** deliverable for CS4880. It provisions AWS infrastructure using **Terraform** and then configures/deploys the **Ghost** blogging platform using **Ansible**.

## What this deploys

- **EC2 web server(s)** (Ubuntu) running:
  - Node.js (NodeSource repo)
  - Nginx
  - Ghost (installed via `ghost-cli`)
- **RDS MySQL** database instance
- **Application Load Balancer (ALB)** in front of the web instances
- **Generated SSH keypair** saved to `~/.ssh` for instance access

> AWS region is currently set to **`us-west-2`** in Terraform.

## Repository layout

- `milestone_3/terraform/` — Terraform configuration for AWS infra (EC2, ALB, RDS, security groups, etc.)
- `milestone_3/ansible/` — Ansible playbook and config to install/configure Ghost and dependencies
- `milestone_3/README.md` — Original milestone notes/feedback

## Prerequisites

- An AWS account with credentials configured locally (e.g., via `aws configure`)
- Terraform installed
- Python + Ansible installed
  - This project includes `milestone_3/ansible/requirements.yml` (collections)
  - There is also a `pyproject.toml` / `uv.lock` for managing Python deps if you use `uv`

## Usage

### 1) Provision infrastructure with Terraform

```bash
cd milestone_3/terraform
terraform init
terraform plan
terraform apply
```

Terraform variables of interest (see `variables.tf`):
- `instance_count` (default: 1)
- `instance_type` (default: `t2.small`)
- `db_user` (default: `foo`)
- `db_pass` (default: `foobarbaz`)

> Note: `db_pass` is marked `sensitive` in Terraform, but it is still a value you provide to Terraform.

### 2) Configure/deploy Ghost with Ansible

Install required collections:

```bash
cd milestone_3/ansible
ansible-galaxy collection install -r requirements.yml
```

Run the playbook:

```bash
ansible-playbook -i inventory playbook.yml
```

The playbook:
- upgrades packages on the target host(s)
- installs Node.js, Nginx, and MySQL client
- installs `ghost-cli`
- discovers the ALB DNS name and RDS endpoint
- runs `ghost install` and prints the Ghost setup URL

After it completes, open:
- `http://<ALB_DNS_NAME>/ghost`

## Notes / caveats

- The Ghost install task is throttled (`throttle: 1`) to avoid race conditions when multiple web instances share the same database.
- The generated Nginx site config name is based on the **ALB DNS name**. If the ALB is recreated, the filename can change and you may need to re-run or clean up configs.
- Credentials may appear in plaintext in Ansible group variables depending on how you set them up. For a real deployment, use **Ansible Vault** or a secret manager.

## Cleanup

To destroy all provisioned AWS resources:

```bash
cd milestone_3/terraform
terraform destroy
```
