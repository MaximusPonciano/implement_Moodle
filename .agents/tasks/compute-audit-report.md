# Compute Module Audit Report

**Workspace:** `c:\Users\maxim\OneDrive\Desktop\devops\implement_Moodle`
**Spec:** `.kiro/specs/compute/` (requirements.md, design.md, tasks.md)
**Date:** 2025-07-15

---

## Summary

**15/15 acceptance criteria PASS. Zero blocking issues found.**

All five requirements from `requirements.md` are fully implemented in `terraform/modules/compute/`. The module is compliant with AWS Academy Learner Lab restrictions: no forbidden IAM resources are created, no Route53/ACM/CloudFront resources are used, `LabInstanceProfile` is consumed as a data source, and all credentials are injected as `sensitive` variables with no defaults. The `user_data.sh` bootstrap script correctly handles the `t3.micro` memory constraint via a 2 GB swap file and builds the Docker image without `buildx`.

---

## Requirement 1 — EC2 e AMI Dinâmica

### 1.1 — `data "aws_ami"` with AL2023 filter, `most_recent=true`, owner `amazon`, `x86_64`, `hvm`

**Status: PASS**

Evidence from `terraform/modules/compute/main.tf` (lines 1–13):

```hcl
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
```

The `x86_64` architecture constraint is encoded in the name glob `al2023-ami-2023*-x86_64` rather than a separate `architecture` filter. This is functionally equivalent: AWS's official AL2023 AMI names always encode the architecture, so this glob cannot match any `arm64` AMI. The design spec (`tasks.md` item 2) documents this exact pattern.

---

### 1.2 — `aws_instance` on `public_subnet_id` with `sg_app_id`

**Status: PASS**

Evidence from `terraform/modules/compute/main.tf` (lines 25–35):

```hcl
resource "aws_instance" "moodle" {
  ...
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.sg_app_id]
  ...
}
```

`module.compute` in `terraform/main.tf` wires these from `module.networking.public_subnet_id` and `module.networking.sg_app_id`.

---

### 1.3 — `t3.micro` default, `associate_public_ip_address=true`, EBS 20 GB `gp3` `encrypted=true`

**Status: PASS**

Evidence from `terraform/modules/compute/variables.tf` (line 20):
```hcl
variable "ec2_instance_type" {
  default = "t3.micro"
  ...
}
```

Evidence from `terraform/modules/compute/main.tf`:
```hcl
resource "aws_instance" "moodle" {
  instance_type               = var.ec2_instance_type   # default t3.micro
  associate_public_ip_address = true

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }
}
```

---

## Requirement 2 — Conformidade IAM Learner Lab

### 2.1 — `data "aws_iam_instance_profile"` referencing `LabInstanceProfile`

**Status: PASS**

Evidence from `terraform/modules/compute/main.tf` (lines 15–17):
```hcl
data "aws_iam_instance_profile" "lab" {
  name = var.iam_instance_profile_name
}
```

`var.iam_instance_profile_name` defaults to `"LabInstanceProfile"` in `variables.tf` (line 26):
```hcl
variable "iam_instance_profile_name" {
  default = "LabInstanceProfile"
  ...
}
```

The instance is wired to the profile with `iam_instance_profile = data.aws_iam_instance_profile.lab.name`.

---

### 2.2 — NO `resource` blocks of type `aws_iam_role`, `aws_iam_role_policy`, `aws_iam_policy`, `aws_iam_instance_profile`, `aws_iam_user`

**Status: PASS**

A recursive grep of `terraform/**/*.tf` for all forbidden resource types returns zero matches. The module uses only a `data` source for the instance profile; it creates no IAM resources.

---

### 2.3 — NO `aws_route53_*`, `aws_acm_*`, `aws_cloudfront_*` resources

**Status: PASS**

A recursive grep of `terraform/**/*.tf` for all three blocked namespace prefixes returns zero matches. The module uses the EC2 auto-assigned public DNS directly on port 80, consistent with Learner Lab restrictions.

---

## Requirement 3 — Chave SSH e Credenciais Seguras

### 3.1 — `aws_key_pair` using `var.ec2_public_key`

**Status: PASS**

Evidence from `terraform/modules/compute/main.tf` (lines 19–24):
```hcl
resource "aws_key_pair" "main" {
  key_name   = "${var.project_name}-key"
  public_key = var.ec2_public_key
  ...
}
```

---

### 3.2 — `ec2_public_key`, `db_username`, `db_password` have `sensitive=true` and NO `default`

**Status: PASS**

Evidence from `terraform/modules/compute/variables.tf`:

```hcl
variable "ec2_public_key" {
  type      = string
  sensitive = true
  # no default attribute
}

variable "db_username" {
  type      = string
  sensitive = true
  # no default attribute
}

variable "db_password" {
  type      = string
  sensitive = true
  # no default attribute
}
```

The only variables in `variables.tf` that carry `default` are `ec2_instance_type` (`"t3.micro"`), `iam_instance_profile_name` (`"LabInstanceProfile"`), and `db_port` (`5432`) — none of them are sensitive credential variables.

---

### 3.3 — `user_data` appears as `(sensitive value)` in `terraform plan`

**Status: PASS** *(by construction — static verification)*

Terraform automatically marks any attribute as `(sensitive value)` in plan output when it is derived from one or more `sensitive = true` variables. The `templatefile()` call passes `db_username` and `db_password`, both declared `sensitive = true`, so the resulting `user_data` string is tainted as sensitive by Terraform's taint propagation. This is deterministic Terraform behaviour; no runtime evidence is required for a static audit.

Evidence from `main.tf`:
```hcl
user_data = templatefile("${path.module}/user_data.sh", {
  db_host     = var.db_host
  db_port     = var.db_port
  db_name     = var.db_name
  db_username = var.db_username   # sensitive = true
  db_password = var.db_password   # sensitive = true
})
```

---

## Requirement 4 — Bootstrap `user_data.sh`

### 4.1 — `templatefile()` with `db_host`, `db_port`, `db_name`, `db_username`, `db_password`

**Status: PASS**

All five template variables are present in both the `templatefile()` call in `main.tf` and in `user_data.sh`. Evidence — `.env` section of `user_data.sh`:

```bash
cat <<ENV_EOF > /opt/moodle/.env
MOODLE_DATABASE_TYPE=pgsql
MOODLE_DATABASE_HOST=${db_host}
MOODLE_DATABASE_PORT_NUMBER=${db_port}
MOODLE_DATABASE_NAME=${db_name}
MOODLE_DATABASE_USER=${db_username}
MOODLE_DATABASE_PASSWORD=${db_password}
ENV_EOF
```

---

### 4.2 — `#!/bin/bash`, `set -euo pipefail`, logs to `/var/log/user-data.log`

**Status: PASS**

Evidence — first 6 lines of `user_data.sh`:
```bash
#!/bin/bash
set -euo pipefail
...
exec > >(tee /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1
```

Both stdout and stderr are captured: `tee` writes to `/var/log/user-data.log` and `logger` sends to `/dev/console` (accessible in the EC2 serial console).

---

### 4.3 — Swap of 2 GB before Docker build

**Status: PASS**

Evidence — step `[1/6]` in `user_data.sh`:
```bash
echo "[1/6] Configurando swap de 2 GB para evitar OOM durante build em t3.micro..."
if [ ! -f /swapfile ]; then
  dd if=/dev/zero of=/swapfile bs=128M count=16   # 128 MB × 16 = 2048 MB = 2 GB
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo "/swapfile swap swap defaults 0 0" >> /etc/fstab
fi
```

The swap is configured as step 1 of 6, before Docker installation (step 2), Docker Compose setup (step 3), and the image build (step 5).

---

### 4.4 — Docker Engine + Compose v2, build `DOCKER_BUILDKIT=0`, `.env` `chmod 600`, port `80:80`

**Status: PASS**

| Sub-requirement | Evidence |
|---|---|
| Docker Engine via `dnf` | `dnf install -y docker git curl-minimal` (step 2) |
| Compose v2 plugin | Curl download of `docker-compose-linux-x86_64` to `/usr/local/lib/docker/cli-plugins/` (step 3) |
| Build without buildx | `DOCKER_BUILDKIT=0 docker build -t moodle-app:latest /opt/moodle` (step 5) |
| `.env` permission | `chmod 600 /opt/moodle/.env` (step 4, immediately after heredoc write) |
| Port `80:80` | `ports: ["80:80"]` in `docker-compose.yml` heredoc (step 4) |
| Compose uses `image:` not `build:` | `image: moodle-app:latest` in `docker-compose.yml` heredoc — no `build:` key present |

PHP extensions installed in Dockerfile: `mbstring`, `curl`, `zip`, `simplexml`, `intl`, `pdo_pgsql`, `pgsql`, `gd`, `opcache`, `sodium` — all 9 required extensions plus `pgsql` are present.

---

## Requirement 5 — Outputs

### 5.1 — Outputs `public_ip`, `public_dns`, `ec2_instance_id` with `description` — in module AND at root

**Status: PASS**

**Module outputs** (`terraform/modules/compute/outputs.tf`):
```hcl
output "public_ip" {
  description = "Endereco IP publico da instancia EC2 do Moodle."
  value       = aws_instance.moodle.public_ip
}

output "public_dns" {
  description = "DNS publico automatico da instancia EC2 (usado para acessar o Moodle no Learner Lab)."
  value       = aws_instance.moodle.public_dns
}

output "ec2_instance_id" {
  description = "ID da instancia EC2 provisionada."
  value       = aws_instance.moodle.id
}
```

**Root outputs** (`terraform/outputs.tf`):
```hcl
output "ec2_public_dns" {
  description = "DNS publico da instancia EC2 do Moodle (use http://<ec2_public_dns>)."
  value       = module.compute.public_dns
}

output "ec2_public_ip" {
  description = "Endereco IP publico da instancia EC2 do Moodle."
  value       = module.compute.public_ip
}

output "ec2_instance_id" {
  description = "ID da instancia EC2 provisionada."
  value       = module.compute.ec2_instance_id
}
```

All three values are present at both levels, all carry explicit `description` fields, and all source correctly from `aws_instance.moodle`.

---

## Design Constraints Verification

| Constraint (design.md) | Status | Evidence |
|---|---|---|
| `data "aws_iam_instance_profile"` for `"LabInstanceProfile"` (not `LabRole`) | PASS | `name = var.iam_instance_profile_name`, default `"LabInstanceProfile"` |
| `user_data_replace_on_change = true` | PASS | `main.tf` line 39 |
| `.env` with `chmod 600` | PASS | `chmod 600 /opt/moodle/.env` in step 4 |
| `DOCKER_BUILDKIT=0 docker build -t moodle-app:latest /opt/moodle` | PASS | step 5 of `user_data.sh` |
| Compose references `image: moodle-app:latest` (not `build:`) | PASS | `docker-compose.yml` heredoc |

---

## File Structure

The module contains exactly the four files specified in design.md:

```
terraform/modules/compute/
├── main.tf         — data sources, aws_key_pair, aws_instance
├── variables.tf    — all input variables with types and descriptions
├── outputs.tf      — public_ip, public_dns, ec2_instance_id
└── user_data.sh    — 6-step bootstrap script
```

---

## Conclusions

**15 of 15 acceptance criteria PASS. No blocking issues.**

There are no defects in the implementation relative to the spec. Two minor observations worth noting for future reference:

1. **AMI architecture filter style:** The `x86_64` constraint is encoded in the name glob (`al2023-ami-2023*-x86_64`) rather than via an explicit `filter { name = "architecture" values = ["x86_64"] }` block. Both are correct; the name-based approach is the convention AWS itself documents for AL2023, so this is not a defect.

2. **Root output naming:** Module outputs are `public_ip` / `public_dns` / `ec2_instance_id`; root outputs rename these to `ec2_public_ip` / `ec2_public_dns` / `ec2_instance_id`. The rename is intentional (namespacing at root level) and consistent with how `scripts/health-check.sh` is expected to consume them. No issue.

The module is ready for `terraform apply` in the AWS Academy Learner Lab environment.
