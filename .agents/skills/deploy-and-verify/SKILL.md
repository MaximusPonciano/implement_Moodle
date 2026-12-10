---
name: deploy-and-verify
description: >-
  Use this skill when deploying, verifying, troubleshooting, or destroying the
  Moodle infrastructure on AWS Learn Lab using Terraform, AWS CLI, and
  scripts/health-check.sh.
---

# Runbook de Deploy e Verificação no AWS Learn Lab

Procedimento operacional seguro para provisionar, validar e destruir o ambiente Moodle na AWS dentro das restrições do **AWS Learn Lab** (`us-east-1`, credenciais STS de ~4 horas).

## 1. Pré-voo de Credenciais e Configuração

1. Valide a sessão AWS atual:
   ```bash
   aws sts get-caller-identity
   ```
   - Confirme que `aws_session_token` está configurado (obrigatório no Learn Lab).
   - Se a sessão tiver mais de **3 horas** de uso ou retornar `ExpiredTokenException`, rotacione as credenciais no portal AWS Academy (**AWS Details → AWS CLI**) antes de rodar o Terraform.
2. Confirme que `terraform/terraform.tfvars` existe localmente com valores reais (inclusive `ssh_allowed_cidr` restrito ao seu IP `/32`) e é ignorado pelo Git:
   ```bash
   git check-ignore -v terraform/terraform.tfvars
   ```

## 2. Provisionamento Terraform

Execute dentro de `terraform/`:

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
```

Revise o plano (`Plan: ... to add, 0 to change, 0 to destroy`) garantindo ausência de destruições indesejadas e aplique:

```bash
terraform apply tfplan
terraform output
```

Anote os outputs obrigatórios: `ec2_public_dns`, `rds_endpoint` e `vpc_id`.

## 3. Validação Pós-Deploy (Boot e Health Check)

1. Aguarde a finalização do `user_data.sh` na EC2 (instalação do Docker + boot inicial do Moodle pode levar de 3 a 8 minutos).
2. Execute o health check a partir da raiz do repositório:
   ```bash
   ./scripts/health-check.sh "http://$(terraform -chdir=terraform output -raw ec2_public_dns)"
   ```
3. Confirme saída `[✓]` com `exit 0` (HTTP 200 na raiz, `/login/index.php` e string `Moodle`).

## 4. Diagnóstico Rápido em Caso de Falha

Consulte `docs/troubleshooting.md` para detalhes:
- **EC2 não responde na porta 80:** verifique SG da EC2 (TCP 80 aberto) e logs de boot via SSH (`sudo cat /var/log/cloud-init-output.log`).
- **Erro de banco no Moodle:** confirme `/opt/moodle/.env` na EC2, SG do RDS permitindo TCP `5432` a partir do SG da EC2 e teste `nc -zv <rds-host> 5432`.

## 5. Encerramento Obrigatório da Sessão (Limpeza)

Ao finalizar a validação, destrua todos os recursos para preservar os créditos do Learn Lab:

```bash
terraform plan -destroy
terraform destroy
```

Confirme no console AWS (ou via `aws ec2 describe-instances` / `aws rds describe-db-instances`) que não restaram instâncias EC2, RDS ou VPC do projeto.
