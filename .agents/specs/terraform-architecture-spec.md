# Especificação Técnica da Arquitetura Terraform (Prova P2)

Fontes oficiais: `devops_20262/provas/prova-segundo-bimestre-pratica.md`, `docs/architecture.md`, `docs/terraform-guide.md`, `docs/security-practices.md` e `docs/aws-learn-lab-setup.md`.

---

## 1. Estrutura de Diretórios Esperada (`terraform/`)

```text
terraform/
├── versions.tf               # required_version >= 1.5 e provider hashicorp/aws ~> 5.0
├── main.tf                   # instancia modules networking, database e compute
├── variables.tf              # variáveis raiz do projeto
├── outputs.tf                # outputs raiz (ec2_public_dns, ec2_public_ip, rds_endpoint, vpc_id)
├── terraform.tfvars.example  # modelo versionado sem valores reais
├── backend.tf.example        # exemplo comentado de backend S3 + DynamoDB
└── modules/
    ├── networking/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── database/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── compute/
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        └── user_data.sh
```

> Nunca versione `.terraform/`, `terraform.tfvars`, `terraform.tfstate` ou `terraform.tfstate.backup`.

---

## 2. Contrato da Raiz (`terraform/`)

### `versions.tf`
- `required_version = ">= 1.5"`
- Provider `hashicorp/aws` `~> 5.0` na região `us-east-1` (`var.aws_region`).

### `variables.tf` (Raiz)
- `aws_region` (`string`, default `"us-east-1"`)
- `project_name` (`string`, default `"moodle-challenge"`)
- `vpc_cidr` (`string`, default `"10.0.0.0/16"`)
- `ec2_instance_type` (`string`, default `"t3.micro"` conforme prova P2 — parametrizável caso queira `t3.medium`)
- `ec2_public_key` (`string`, `sensitive = true`, **sem default**, chave pública OpenSSH para `aws_key_pair`)
- `ssh_allowed_cidr` (`string`, default `"0.0.0.0/0"` **apenas com aviso explícito de segurança** na `description` recomendando `/32` do seu IP)
- `db_name` (`string`, default `"moodle"`)
- `db_username` (`string`, `sensitive = true`, **sem default**)
- `db_password` (`string`, `sensitive = true`, **sem default**)

### `outputs.tf` (Raiz)
- `ec2_public_dns` → `module.compute.public_dns`
- `ec2_public_ip` → `module.compute.public_ip`
- `rds_endpoint` → `module.database.rds_endpoint`
- `vpc_id` → `module.networking.vpc_id`

---

## 3. Contrato dos Módulos (Alinhado à Prova P2)

### Módulo `networking` (`10%`)
- **Recursos obrigatórios:**
  - `aws_vpc`: `cidr_block = var.vpc_cidr` (`10.0.0.0/16`), `enable_dns_hostnames = true`, `enable_dns_support = true`.
  - **Pelo menos 2 subnets públicas** em AZs distintas (ex.: `10.0.1.0/24` em `us-east-1a`, `10.0.2.0/24` em `us-east-1b`), com `map_public_ip_on_launch = true`.
  - **Pelo menos 2 subnets privadas** em AZs distintas (ex.: `10.0.11.0/24` em `us-east-1a`, `10.0.12.0/24` em `us-east-1b`).
  - `aws_internet_gateway` associado à VPC.
  - `aws_route_table` pública (`0.0.0.0/0` → IGW) com `aws_route_table_association` para **todas as subnets públicas**.
  - Security Group **`sg-app`** (EC2):
    - Ingress TCP `80` de `["0.0.0.0/0"]`
    - Ingress TCP `22` de `[var.ssh_allowed_cidr]`
    - Egress irrestrito (`protocol = "-1"`, `["0.0.0.0/0"]`)
  - Security Group **`sg-db`** (RDS):
    - Ingress TCP `5432` com `security_groups = [aws_security_group.app.id]` (nunca `0.0.0.0/0`)
    - Egress padrão ou restrito à VPC
- **Outputs esperados:** `vpc_id`, `public_subnet_ids` (e `public_subnet_id`), `private_subnet_ids`, `sg_app_id` (ou `ec2_security_group_id`), `sg_db_id` (ou `rds_security_group_id`).

### Módulo `database` (`10%`)
- **Recursos obrigatórios:**
  - `aws_db_subnet_group`: usando as subnets privadas de ≥ 2 AZs.
  - `aws_db_instance`:
    - `engine = "postgres"`, `engine_version = "15"`
    - `instance_class = "db.t3.micro"`
    - `allocated_storage = 20`
    - `db_name = var.db_name`, `username = var.db_username`, `password = var.db_password`
    - `db_subnet_group_name = aws_db_subnet_group.this.name`
    - `vpc_security_group_ids = [var.sg_db_id]`
    - `publicly_accessible = false` (obrigatório)
    - `skip_final_snapshot = true`
- **Outputs esperados (para consumo pelo `compute`):**
  - `rds_endpoint` / `db_host` (host sem porta via `address` + `endpoint`)
  - `rds_port` (`5432`)
  - `db_name`
  - `db_username` (`sensitive = true`)
  - `db_password` (`sensitive = true`)

### Módulo `compute` (`10%`)
- **Data sources obrigatórios:**
  - `data "aws_ami"` para **Amazon Linux 2023** (ou Ubuntu 22.04), `most_recent = true`.
  - `data "aws_iam_instance_profile"` para o perfil existente do Learner Lab (`LabInstanceProfile` ou `LabRole` — confirmar na conta antes do `apply`; nunca criar `aws_iam_role` ou `aws_iam_instance_profile`).
- **Recursos obrigatórios:**
  - `aws_key_pair`: `public_key = var.ec2_public_key`.
  - `aws_instance`:
    - `ami = data.aws_ami.this.id`
    - `instance_type = var.ec2_instance_type` (`t3.micro` padrão da prova)
    - `subnet_id = var.public_subnet_ids[0]`
    - `vpc_security_group_ids = [var.sg_app_id]`
    - `key_name = aws_key_pair.this.key_name`
    - `iam_instance_profile = data.aws_iam_instance_profile.lab.name`
    - `user_data = templatefile("${path.module}/user_data.sh", { ... })`
    - `user_data_replace_on_change = true`
- **Outputs esperados:** `public_ip`, `public_dns` (e `ec2_instance_id`).

---

## 4. Contrato do `user_data.sh`

Local: `terraform/modules/compute/user_data.sh`:
1. Cabeçalho `#!/bin/bash` e `set -euo pipefail`.
2. Instalar Docker Engine (24+) e Docker Compose v2 via `dnf` (AL2023) ou `apt` (Ubuntu 22.04).
3. Habilitar e iniciar Docker (`systemctl enable --now docker`).
4. Preparar `/opt/moodle/` com `docker-compose.yml` (Moodle na porta `80:80`, sem banco local) e `.env` preenchido com host (`address` sem `:5432`), porta, nome do banco, usuário e senha vindos do `templatefile()`.
5. Subir o Moodle com `docker compose up -d` automaticamente no boot.
