# Plano Geral de Ação — Prova P2 (Moodle Docker AWS Challenge)

> Mapa-mestre em **10 fases** baseado em `AGENTS.md`, `.agents/` e `devops_20262/provas/prova-segundo-bimestre-pratica.md`. Use este documento como base para gerar um mini-plano executável para cada fase.

---

## Visão Geral e Dependências entre Fases

```mermaid
flowchart LR
    F1["Fase 1<br/>Setup & AWS"] --> F2["Fase 2<br/>Docker Local (15%)"]
    F1 --> F3["Fase 3<br/>TF Base + networking (10%)"]
    F3 --> F4["Fase 4<br/>TF database (10%)"]
    F4 --> F5["Fase 5<br/>TF compute + plan (10%)"]
    F5 --> F6["Fase 6<br/>Deploy AWS & Destroy"]
    F5 --> F7["Fase 7<br/>CI/CD terraform-plan (15%)"]
    F5 --> F8["Fase 8<br/>architecture-design.md<br/>(15% ELIMINATÓRIO)"]
    F5 --> F9["Fase 9<br/>Kiro Spec + Workflow (15%)"]
    F2 --> F10["Fase 10<br/>QA, pytest & Entrega (10%)"]
    F6 --> F10
    F7 --> F10
    F8 --> F10
    F9 --> F10
```

---

## Mapa Resumo das 10 Fases

| Fase | Foco Principal | Entregável / Peso | Skill `.agents` | Evidência / Saída Esperada | Status |
|:-:|---|---:|---|---|:---:|
| **1** | Setup Git, `.gitignore` e AWS Learner Lab | Pré-requisito | `security-audit` | Branch `feature/terraform-aws`, `.gitignore` ajustado, `aws sts get-caller-identity` OK (`LabInstanceProfile` confirmado) | [x] |
| **2** | Ambiente Docker Local | Entregável 1 (`15%`) | `dev-docker-moodle` | `http://localhost:8080` + `health-check.sh` OK + **screenshot** | [x] |
| **3** | Raiz `terraform/` + Módulo `networking` | Entregável 2 (`10%`) | `dev-terraform-module` | VPC, ≥2 públicas + ≥2 privadas, `sg-app`, `sg-db`, `validate` OK | [x] |
| **4** | Módulo `database` (RDS PostgreSQL 15) | Entregável 2 (`10%`) | `dev-terraform-module` | RDS privado (`publicly_accessible = false`) + outputs p/ `compute` | [x] |
| **5** | Módulo `compute` (`user_data.sh`) + `plan` | Entregável 2 (`10%`) | `dev-terraform-module` | EC2 + `user_data.sh` + **screenshots** (`fmt`, `validate`, `plan`) | [x] |
| **6** | Deploy Real na AWS + Health Check + Destroy | Validação E2E | `deploy-and-verify` | Moodle no DNS público da EC2 (`exit 0`) + `terraform destroy` | [x] |
| **7** | Workflow `terraform-plan.yml` (PR + comentário) | Entregável 4 (`15%`) | `dev-cicd-workflows` | PR no fork com plano comentado + **screenshot Actions** | [x] |
| **8** | Documento `docs/architecture-design.md` | Entregável 3 (`15%` ⚠️) | `dev-architecture-doc` | 7 H2 intactos, zero `<!-- TODO: -->`, diagrama + custos | [x] |
| **9** | Kiro Spec + Kiro Workflow *(Estratégia Híbrida)* | Entregável 5 (`15%`) | *(Kiro IDE — `investigate`)* | `.kiro/specs/compute/` + **screenshot Kiro** (`kiro-workflow.jpg`) + resumo 2–5 linhas | [x] |
| **10** | `README.md`, `pytest`, QA e PR em `devops_20262` | Entregável 6 (`10%`) | `qa-review`, `prepare-p2-submission` | **Screenshot `pytest -v`** + PR `[Prova P2]` com **só `entrega.md`** | [x] |

---

## Detalhamento por Fase

### Fase 1 — Setup de Repositórios, `.gitignore` e AWS Learner Lab
- **Objetivo:** preparar o ambiente local, branches e acesso temporário da AWS antes de codar.
- **Specs/Rules:** `.agents/rules/02-prohibitions-and-security.md`, `.agents/rules/03-git-and-commits.md`.
- **Escopo:**
  - Confirmar forks pessoais (`implement_Moodle` e `devops_20262`) e criar branch de trabalho no `implement_Moodle` (ex.: `feature/terraform-aws`).
  - Ajustar `.gitignore` adicionando `.terraform/` e liberando `!.kiro/specs/` (preservando os 7 padrões obrigatórios de segurança).
  - Validar ferramentas (`docker`, `terraform`, `aws`, `python`/`pytest`) e configurar `~/.aws/credentials` com `aws_session_token` em `us-east-1`.
  - Confirmar na conta Learner Lab o nome do instance profile existente (`LabInstanceProfile` ou `LabRole`).
- **Critério de pronto:** `aws sts get-caller-identity` válido e `git check-ignore` protegendo `.env`, `.terraform/`, `*.tfvars`, `*.tfstate*`, `*.pem`.

---

### Fase 2 — Validação do Ambiente Docker Local (`Entregável 1 — 15%`)
- **Objetivo:** provar que o stack local de referência sobe sem erros e persiste dados.
- **Skill:** `dev-docker-moodle`.
- **Escopo:**
  - Copiar `docker/.env.example` → `docker/.env` (não versionado) e ajustar senhas locais.
  - Rodar `docker compose -f docker/docker-compose.yml config --quiet` e `docker compose up -d`.
  - Validar `http://localhost:8080`, `./scripts/health-check.sh http://localhost:8080` e persistência após `docker compose restart`.
- **Evidência:** screenshot do Moodle em `http://localhost:8080` + `docker compose ps` salvo em `screenshots/`.
- **Critério de pronto:** Moodle saudável (`exit 0`) e evidência salva no fork.

---

### Fase 3 — Estrutura Raiz `terraform/` + Módulo `networking` (`Entregável 2 — 10%`)
- **Objetivo:** criar o alicerce Terraform e toda a camada de rede segura em 2 AZs.
- **Skill/Spec:** `dev-terraform-module`, `.agents/specs/terraform-architecture-spec.md`.
- **Escopo:**
  - Raiz: `versions.tf` (`>= 1.5`, AWS `~> 5.0`), `variables.tf`, `terraform.tfvars.example`, `backend.tf.example`, `main.tf`, `outputs.tf`.
  - Módulo `networking`: VPC (`10.0.0.0/16`, DNS hostnames ativo), **≥ 2 subnets públicas** + **≥ 2 subnets privadas** em AZs distintas (`us-east-1a`, `us-east-1b`), IGW, route table pública, `sg-app` (HTTP `80`, SSH `22` via `var.ssh_allowed_cidr` com aviso) e `sg-db` (TCP `5432` **somente do `sg-app`**).
  - Incluir comentário `# TODO: (Opcional) ...` nos `.tf` (exceto `versions.tf`) para manter `tests/test_todo_comments.py` verde sem stubs pendentes.
- **Critério de pronto:** `terraform fmt -check -recursive`, `terraform init -backend=false` e `terraform validate` passando.

---

### Fase 4 — Módulo `database` (`Entregável 2 — 10%`)
- **Objetivo:** provisionar o banco gerenciado isolado em subnets privadas.
- **Skill/Spec:** `dev-terraform-module`, `.agents/specs/terraform-architecture-spec.md`.
- **Escopo:**
  - `aws_db_subnet_group` nas subnets privadas (≥ 2 AZs).
  - `aws_db_instance` PostgreSQL 15 `db.t3.micro` (20 GB, `publicly_accessible = false`, `skip_final_snapshot = true`, `sg-db`).
  - Variáveis `db_username` e `db_password` com `sensitive = true` e sem `default`.
  - Outputs de conexão (`rds_endpoint`/`db_host`, `rds_port`, `db_name`, `db_username`, `db_password`) expostos para o módulo `compute`.
- **Critério de pronto:** módulo integrado em `terraform/main.tf` e `terraform/outputs.tf` com `fmt` + `validate` verdes.

---

### Fase 5 — Módulo `compute` (`user_data.sh`) e `terraform plan` (`Entregável 2 — 10%`)
- **Objetivo:** provisionar a EC2 com boot automatizado do Moodle conectado ao RDS e validar o plano completo.
- **Skills/Spec:** `dev-terraform-module`, `security-audit`, `.agents/specs/terraform-architecture-spec.md`.
- **Escopo:**
  - Módulo `compute`: `data "aws_ami"` (Amazon Linux 2023 ou Ubuntu 22.04), `data "aws_iam_instance_profile"` (`LabInstanceProfile`/`LabRole`), `aws_key_pair` (`ec2_public_key` `sensitive = true` sem `default`), `aws_instance` (`t3.micro` via variável), outputs `public_ip` e `public_dns`.
  - `user_data.sh` via `templatefile()`: `#!/bin/bash`, `set -euo pipefail`, instala Docker 24+ e Compose v2, gera `/opt/moodle/` com `docker-compose.yml` (porta `80:80`) e `.env` apontando para o host do RDS, executa `docker compose up -d`.
  - Criar `terraform/terraform.tfvars` local (git-ignored) e rodar `fmt`, `validate` e `plan`.
- **Evidências:** screenshots de `terraform fmt -check -recursive`, `terraform validate` e `terraform plan` salvos em `screenshots/`.
- **Critério de pronto:** `terraform plan` sem erros e zero alertas na auditoria de segurança.

---

### Fase 6 — Deploy Real na AWS, Health Check e `terraform destroy`
- **Objetivo:** validar o ambiente real na nuvem e destruir os recursos ao finalizar.
- **Skill:** `deploy-and-verify`.
- **Escopo:**
  - Confirmar token STS (< 3h), rodar `terraform apply` e aguardar boot do `user_data.sh`.
  - Executar `./scripts/health-check.sh http://<ec2_public_dns>` até `exit 0` (usando `docs/troubleshooting.md` se necessário).
  - Executar `terraform plan -destroy` e `terraform destroy` ao concluir a validação.
- **Critério de pronto:** Moodle validado via DNS público da EC2 e 100% dos recursos destruídos na AWS.

---

### Fase 7 — Pipeline CI/CD `terraform-plan.yml` (`Entregável 4 — 15%`)
- **Objetivo:** automatizar a validação do Terraform a cada Pull Request no fork.
- **Skill/Spec:** `dev-cicd-workflows`, `.agents/specs/cicd-and-testing-spec.md`.
- **Escopo:**
  - Implementar `.github/workflows/terraform-plan.yml` (removendo `placeholder`/`if: false`) com trigger `pull_request` (+ `workflow_dispatch`), `permissions: { contents: read, pull-requests: write }`, `aws-actions/configure-aws-credentials@v4` com `AWS_SESSION_TOKEN`, `init`, `validate`, `plan -no-color`, comentário automático na PR e falha (`exit != 0`) em erros.
  - Garantir `name:` e comentário `# ...` em todo step `run:`.
  - Configurar secrets no fork (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`) e abrir PR no fork.
- **Evidência:** screenshot da execução verde na aba **Actions** (e comentário na PR) salvo em `screenshots/`.
- **Critério de pronto:** workflow verde no PR e `test_workflow_step_comments.py` passando.

---

### Fase 8 — Documento de Arquitetura `docs/architecture-design.md` (`Entregável 3 — 15%` ⚠️ Eliminatório)
- **Objetivo:** entregar o desenho técnico obrigatório coerente com o Terraform implementado.
- **Skill/Spec:** `dev-architecture-doc`, `.agents/specs/architecture-doc-spec.md`.
- **Escopo:**
  - Copiar `docs/architecture-design-template.md` → `docs/architecture-design.md` (preservando o template original e os 7 títulos H2 obrigatórios).
  - Criar diagrama atualizado (`VPC`, 2 públicas + 2 privadas, `sg-app`, `sg-db`, `EC2`, `RDS`, `Internet → IGW → EC2 → RDS`).
  - Preencher decisões técnicas, componentes reais, segurança, escalabilidade e estimativa de custo (AWS Pricing Calculator com link).
  - Remover 100% dos marcadores `<!-- TODO: -->`.
- **Critério de pronto:** zero `<!-- TODO: -->`, 7 H2 exatos e fidelidade total ao código Terraform.

---

### Fase 9 — Kiro Spec e Kiro Workflow (`Entregável 5 — 15%` — Estratégia Híbrida)
- **Objetivo:** cumprir o entregável de Kiro de forma pontual, real e transparente.
- **Spec/Rule:** `.agents/rules/01-project-standards.md`, `.agents/specs/challenge-requirements.md`.
- **Escopo:**
  - Abrir o fork no **Kiro** e criar/revisar a Spec de um módulo (ex.: `networking` ou `compute`) em `.kiro/specs/<modulo>/` contendo **Requirements**, **Design** e **Tasks** (com ≥ 1 tarefa concluída).
  - Executar ≥ 1 **Kiro Workflow** (`feature-pipeline` ou `investigate`).
  - Redigir descrição de 2–5 linhas para o `entrega.md` explicando o que a IA gerou, ajustes manuais feitos e problema resolvido (**sem** exportar histórico de chat).
- **Evidências:** `.kiro/specs/<modulo>/` versionado no fork + screenshot da interface do Kiro em `screenshots/`.
- **Critério de pronto:** Spec completa versionada e screenshot oficial salvo.

---

### Fase 10 — Organização, QA Final, `pytest` e Entrega Oficial (`Entregável 6 — 10%`)
- **Objetivo:** concluir a qualidade do fork, validar testes e abrir o PR único de entrega.
- **Skills:** `qa-review`, `security-audit`, `git-commit-helper`, `prepare-p2-submission`.
- **Escopo:**
  - Atualizar `README.md` (pré-requisitos, Docker local, Terraform apply e como obter a URL pública do Moodle).
  - Rodar `cd tests && pytest -v` (salvar screenshot 100% verde em `screenshots/`), `security-audit` e `qa-review`.
  - Conferir commits semânticos (Conventional Commits) e dar push final no fork de `implement_Moodle`.
  - No fork de `devops_20262`, criar branch `prova2/SEU-RA` contendo **somente** `entregas/provaSegundoBi/SEU-RA/entrega.md` (links para o fork + declaração **Antigravity + Kiro** em `## Ferramentas de IA utilizadas`), commit `feat(prova2): entrega - SEU NOME (RA: SEU-RA)` e PR `[Prova P2] RA: SEU-RA - SEU NOME`.
- **Critério de pronto:** QA sem bloqueantes, `pytest -v` verde, fork completo e PR único aberto em `devops_20262`.

---

## Modelo Rápido para Mini-Plano de Cada Fase

Ao iniciar qualquer fase, peça: *"Gera o mini-plano detalhado da Fase X"* contendo:
1. Pré-requisitos e arquivos que serão criados/alterados.
2. Comandos exatos de implementação e validação.
3. Evidência/screenshot a salvar em `screenshots/` (quando aplicável).
4. Commit semântico sugerido (`git-commit-helper`) ao finalizar a fase.
