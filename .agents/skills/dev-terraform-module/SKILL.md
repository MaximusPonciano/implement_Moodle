---
name: dev-terraform-module
description: >-
  Use this skill when creating, modifying, or debugging Terraform root files,
  the networking/compute/database modules, or the EC2 user_data.sh bootstrap
  script in the terraform/ directory for the AWS Academy Learner Lab.
---

# Desenvolvimento de Módulos Terraform (Prova P2)

Procedimento padrão para implementar ou atualizar `terraform/` respeitando a Prova P2 e as restrições do AWS Academy Learner Lab.

## Pré-leitura Obrigatória

1. Leia `.agents/specs/terraform-architecture-spec.md`.
2. Consulte `.agents/rules/02-prohibitions-and-security.md` e `.agents/specs/cicd-and-testing-spec.md` (sobre `test_todo_comments.py`).

## Passos de Execução

1. **Garantir estrutura raiz (`terraform/`):**
   - Crie ou valide `versions.tf` (`>= 1.5`, `hashicorp/aws ~> 5.0`, `us-east-1`), `main.tf`, `variables.tf`, `outputs.tf`, `terraform.tfvars.example` e `backend.tf.example`.
   - Exporte os outputs raiz: `ec2_public_dns`, `ec2_public_ip`, `rds_endpoint`, `vpc_id`.
2. **Implementar os módulos (`terraform/modules/{networking,database,compute}/`):**
   - Garanta `main.tf`, `variables.tf` e `outputs.tf` completos em cada módulo.
   - Em `networking`: VPC (`10.0.0.0/16`), **≥ 2 subnets públicas** + **≥ 2 subnets privadas** em AZs distintas (`us-east-1a`, `us-east-1b`), IGW, route table pública associada às subnets públicas, `sg-app` (HTTP `80`, SSH `22` via `var.ssh_allowed_cidr` com aviso de segurança) e `sg-db` (TCP `5432` exclusivamente a partir do `sg-app`).
   - Em `database`: `aws_db_subnet_group` nas subnets privadas (≥ 2 AZs) e `aws_db_instance` PostgreSQL 15 `db.t3.micro`, 20 GB, `publicly_accessible = false`, expondo parâmetros de conexão (`rds_endpoint`/`db_host`, `rds_port`, `db_name`, `db_username`, `db_password`) como outputs para o `compute` (variáveis e outputs sensíveis com `sensitive = true`, sem `default`).
   - Em `compute`: AMI Amazon Linux 2023 (ou Ubuntu 22.04), `aws_key_pair`, perfil existente do Learner Lab (`LabInstanceProfile` ou `LabRole` via `data "aws_iam_instance_profile"` — validar na conta antes do `apply`), `aws_instance` `t3.micro` (parametrizável via `var.ec2_instance_type`) na subnet pública, `user_data.sh` via `templatefile()`, outputs `public_ip` e `public_dns`.
3. **Implementar `terraform/modules/compute/user_data.sh`:**
   - Inicie com `#!/bin/bash` e `set -euo pipefail`.
   - Instale Docker Engine 24+ e Docker Compose v2, habilite o serviço, gere `/opt/moodle/` com `docker-compose.yml` (porta `80:80`) e `.env` com as variáveis do RDS (host sem `:5432`) e suba com `docker compose up -d`.
4. **Compatibilidade com `tests/test_todo_comments.py`:**
   - Sem deixar nenhum recurso incompleto, adicione um comentário opcional de melhoria futura (`# TODO: (Opcional) ...`) em cada `.tf` e `.sh` (exceto `versions.tf`) para manter `cd tests && pytest -v` 100% verde.
5. **Verificar proibições:**
   - Zero `resource "aws_iam_*"`, `aws_route53_*`, `aws_acm_*` ou `aws_cloudfront_*`.
   - Zero arquivos `.terraform/`, `*.tfvars` ou `terraform.tfstate*` rastreados pelo Git.

## Validação Obrigatória (e Evidências da Prova)

Execute dentro de `terraform/` e capture screenshots para o fork:

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan
```
