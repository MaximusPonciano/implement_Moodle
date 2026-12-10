---
name: security-audit
description: >-
  Use this skill when auditing the repository for leaked credentials, insecure
  Git tracking (including .terraform/ and .env), permissive Security Groups,
  public RDS settings, or prohibited AWS Academy Learner Lab resources.
---

# Auditoria de Segurança (`security-audit` — Prova P2)

Executa auditoria focada nas regras de segurança da Prova P2 (`docs/security-practices.md` e `.agents/rules/02-prohibitions-and-security.md`).

## Checklist de Auditoria

### 1. Secrets e Arquivos Sensíveis no Git
- Liste arquivos rastreados (`git ls-files`) e garanta **zero** correspondências para:
  - `.env` (exceto `.env.example`)
  - `.terraform/`
  - `*.tfvars` (exceto `*.tfvars.example`)
  - `terraform.tfstate` e `terraform.tfstate.backup`
  - `*.pem`, `*.key`, `id_rsa`
- Verifique se `.gitignore` cobre `.terraform/` e preserva os 7 padrões obrigatórios (`*.tfvars`, `terraform.tfstate`, `terraform.tfstate.backup`, `.env`, `*.pem`, `*.key`, `id_rsa`). Caso `!.kiro/specs/` esteja liberado para o Entregável 5, confirme que o restante de `.kiro/` continua ignorado e que nenhum secret foi escrito nas specs.
- Varra working tree e commits recentes (`git log -p -n 10` ou `Select-String`) por:
  - `AKIA[0-9A-Z]{16}` (chave permanente — **crítico**)
  - `ASIA[0-9A-Z]{16}` (chave temporária STS)
  - `BEGIN (RSA|OPENSSH|EC) PRIVATE KEY`
  - Senhas literais em `docker-compose.yml`, `*.tf`, `*.tfvars.example`, `.github/workflows/*.yml`, `user_data.sh` e `.kiro/specs/`.

### 2. Segurança de Infraestrutura Terraform
- **Variáveis sensíveis:** `db_username`, `db_password` e `ec2_public_key` têm `sensitive = true` e **sem** `default`.
- **Banco de dados:** `aws_db_instance` com `publicly_accessible = false`.
- **Security Group `sg-db`:** porta `5432` permite origem **somente** do `sg-app`, nunca `0.0.0.0/0`.
- **Security Group `sg-app`:** porta `22` usa `var.ssh_allowed_cidr` (não hardcoded `0.0.0.0/0`) com aviso explícito na `description`.
- **Learner Lab:** zero blocos `resource` de `aws_iam_*`, `aws_route53_*`, `aws_acm_*` ou `aws_cloudfront_*`; apenas `LabInstanceProfile` / `LabRole` pré-existente.

## Saída Esperada

Reporte cada item como `OK`, `ATENÇÃO` ou `CRÍTICO`. Caso detecte `AKIA*` ou `ASIA*` no histórico Git, acione imediatamente o **Protocolo de Incidente** de `.agents/rules/02-prohibitions-and-security.md` antes de qualquer `git push`.
