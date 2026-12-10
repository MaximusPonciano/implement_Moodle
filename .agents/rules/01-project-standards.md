# Padrões de Código e Boas Práticas (Prova P2)

Estas regras definem **como o código, pipelines, Kiro Specs e documentação devem ser produzidos** no repositório **Moodle Docker AWS Challenge**.

---

## 1. Terraform (HCL)

- **Versões e região:**
  - Terraform `>= 1.5` e provider `hashicorp/aws` com constraint `~> 5.0` em `terraform/versions.tf`.
  - Região padrão fixa em `us-east-1` (AWS Academy Learner Lab).
- **Estrutura obrigatória em `terraform/`:**
  - Raiz: `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `terraform.tfvars.example`, `backend.tf.example`.
  - Módulos em `terraform/modules/{networking,compute,database}/`, cada um contendo `main.tf`, `variables.tf` e `outputs.tf` completos (sem stubs vazios).
  - Script de inicialização em `terraform/modules/compute/user_data.sh`.
- **Padrões por módulo (alinhados à Prova P2):**
  - `networking`: VPC com CIDR documentado (`10.0.0.0/16`), pelo menos **2 subnets públicas** + **2 subnets privadas** em Availability Zones distintas (`us-east-1a`, `us-east-1b`), Internet Gateway, Route Table associando as subnets públicas à saída para a Internet e Security Groups `sg-app` (HTTP `80` e SSH `22` restrito via `var.ssh_allowed_cidr`) e `sg-db` (TCP `5432` **somente a partir do `sg-app`**).
  - `compute`: EC2 `t3.micro` (parametrizável via `var.ec2_instance_type`), AMI Amazon Linux 2023 (ou Ubuntu 22.04) na subnet pública, `iam_instance_profile` usando o perfil pré-existente `LabInstanceProfile` / `LabRole` (conforme disponível na conta Learner Lab — sem criar role IAM), `aws_key_pair`, `user_data.sh` via `templatefile()`, e outputs `public_ip` e `public_dns`.
  - `database`: RDS PostgreSQL 15 `db.t3.micro` em subnets privadas (`publicly_accessible = false`), `aws_db_subnet_group` cobrindo ≥ 2 AZs privadas, expondo parâmetros de conexão (`host`/`rds_endpoint`, `porta`, `nome`, `usuário`, `senha`) como outputs para o módulo `compute` (com `sensitive = true` nos sensíveis).
- **Variáveis, outputs e qualidade:**
  - Toda `variable` deve declarar `type` e `description`; todo `output` deve declarar `description` e `value`.
  - Variáveis sensíveis (`db_username`, `db_password`, `ec2_public_key`) DEVEM declarar `sensitive = true` e **não** possuir `default`.
  - `ssh_allowed_cidr` deve ter `description` com aviso explícito de segurança recomendando restringir ao IP `/32` do usuário.
  - Outputs raiz obrigatórios: `ec2_public_dns` (`public_dns`), `rds_endpoint`, `vpc_id` (e opcionalmente `ec2_public_ip`).
  - Tags mínimas (`Name`, `Project = var.project_name`, `ManagedBy = "Terraform"`).
  - Formatar e validar antes de commitar: `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate`.

---

## 2. Docker e Docker Compose

- **Imagem (`docker/Dockerfile`):** manter `FROM php:8.1-apache`, Moodle `4.1+`, as **9 extensões PHP obrigatórias** (`mbstring`, `curl`, `zip`, `simplexml`, `intl`, `pdo_pgsql`, `gd`, `opcache`, `sodium`), limpeza de cache `apt` na mesma camada `RUN` e conformidade com `hadolint`.
- **Orquestração (`docker/docker-compose.yml`):** interpolação `${VAR_NAME}` em todas as variáveis de credencial (`PASSWORD`, `SECRET`, `KEY`, `TOKEN`), `healthcheck` no `db`, `depends_on: condition: service_healthy` no `moodle` e volumes nomeados (`db_data`, `moodle_data`, `moodle_www`).
- Valide sempre com `docker compose -f docker/docker-compose.yml config --quiet` e capture evidência em `http://localhost:8080`.

---

## 3. Shell Scripts (`scripts/` e `user_data.sh`)

- Inicie scripts Bash com `#!/bin/bash` e `set -euo pipefail`, usando aspas duplas em expansões de variáveis.
- Em `scripts/health-check.sh`, preserve `${1:-http://localhost:8080}` e `set -euo pipefail`.
- Em `terraform/modules/compute/user_data.sh`, instale Docker Engine 24+ e Docker Compose v2, copie/renderize o `docker-compose.yml` e o `.env` com as variáveis do RDS (sem `:5432` no host) e execute `docker compose up -d` no boot.

---

## 4. CI/CD (GitHub Actions)

- Em `.github/workflows/*.yml`:
  - Todo step com `run:` DEVE ter `name:` não-vazio e comentário `# ...` explicativo (validado por `tests/test_workflow_step_comments.py`).
  - Pin actions por major version (`actions/checkout@v4`, `aws-actions/configure-aws-credentials@v4`, `hashicorp/setup-terraform@v3`).
- **`terraform-plan.yml` (obrigatório na Prova P2):**
  - Deve executar em **`pull_request`** (podendo manter `workflow_dispatch`), autenticar com `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` e `AWS_SESSION_TOKEN` (`us-east-1`), rodar `terraform init`, `terraform validate` e `terraform plan -no-color`, publicar a saída como **comentário no PR** (`actions/github-script` ou step de comentário do `setup-terraform`) e falhar com `exit code != 0` se houver erros.

---

## 5. Kiro Spec, Documentação e Organização (Entregáveis 3, 5 e 6)

- **Kiro Spec e Estratégia Híbrida (Entregável 5):**
  - Estratégia adotada: desenvolvimento principal no **Antigravity** + uso pontual e real do **Kiro** para gerar/revisar a Spec em `.kiro/specs/<nome-do-modulo>/` (`Requirements`, `Design` e `Tasks` com ≥ 1 concluída) e executar ≥ 1 **Kiro Workflow** com screenshot no fork.
  - **Transparência de IA:** **não** é necessário exportar ou colar histórico/transcrição de chat da IA; documente apenas o resumo de 2–5 linhas no Entregável 5 (o que a IA gerou, ajustes manuais e problema resolvido) e declare **Antigravity + Kiro** em `## Ferramentas de IA utilizadas` no `entrega.md`.
- **Arquitetura:** criar `docs/architecture-design.md` a partir de `docs/architecture-design-template.md` mantendo os 7 títulos H2 exatos e zero `<!-- TODO: -->`.
- **Organização (Entregável 6):** garantir `.gitignore` cobrindo `.terraform/`, `.env`, `*.tfstate*`, `*.tfvars`; atualizar `README.md` (pré-requisitos, ambiente local, Terraform apply e como obter a URL pública do Moodle); manter `cd tests && pytest -v` passando.
