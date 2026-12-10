# AGENTS.md — Moodle Docker AWS Challenge (Prova P2)

> Guia mestre para agentes operando no repositório **Moodle Docker AWS Challenge** (Disciplina de DevOps — ADS, Semestre 2026.2).

## Contexto e Stack do Projeto

Este repositório é a base da **Parte Prática da Prova do 2º Bimestre** (`50%` da nota = `5,0 pontos`). Ele combina **ambiente Docker local** (já entregue) com **infraestrutura AWS em Terraform**, **CI/CD no GitHub Actions**, **documentação de arquitetura**, **Kiro Spec/Workflow** e **entrega via `entrega.md` no repositório da disciplina (`devops_20262`)**.

| Tecnologia | Requisito / Versão | Observação |
|---|---|---|
| **Docker / Compose** | Engine `24.x+` / Compose v2 | Base `php:8.1-apache` + Moodle `4.1+` + PostgreSQL `15` (`http://localhost:8080`) |
| **Terraform / AWS** | Terraform `>= 1.5`, Provider AWS `~> 5.0` | Região fixa `us-east-1`, ambiente **AWS Academy Learner Lab** (STS ~4h) |
| **CI/CD** | GitHub Actions | `terraform-validate.yml`, `docker-lint.yml`, `health-check.yml`, `terraform-plan.yml` (PR + comentário) |
| **Kiro** | Spec + Workflow | Spec em `.kiro/specs/<modulo>/` + screenshot e resumo do Kiro Workflow |
| **Testes** | Python `>= 3.8`, `pytest`, `hypothesis`, `pyyaml` | `cd tests && pytest -v` passando (não requer AWS) |

## Entregáveis Oficiais da Prova P2 (100% = 5,0 pts)

1. **Ambiente Docker local validado (`15%`):** `docker compose up -d` em `docker/`, acesso em `http://localhost:8080`, `.env` fora do Git, screenshot de evidência.
2. **Infraestrutura Terraform completa (`30%`):** módulos `networking` (`10%`), `compute` (`10%`) e `database` (`10%`) + `user_data.sh` + screenshots (`fmt`, `validate`, `plan`).
3. **Documento de arquitetura (`15%` — ⚠️ ELIMINATÓRIO):** `docs/architecture-design.md` preenchido a partir do template, zero `<!-- TODO: -->`. Sua ausência zera a parte prática.
4. **Workflows de CI/CD (`15%`):** `terraform-plan.yml` rodando a cada **Pull Request** (`init`, `validate`, `plan -no-color`, comentário automático no PR) + screenshot na aba Actions.
5. **Uso do Kiro e Kiro Workflows (`15%`):** Kiro Spec (`8%`) em `.kiro/specs/<modulo>/` (`Requirements`, `Design`, `Tasks` com ≥1 concluída) + Kiro Workflow (`7%`) com screenshot e descrição (2–5 linhas).
6. **Organização, documentação e boas práticas (`10%`):** `.gitignore` cobrindo `.terraform/`, `.env`, `*.tfstate*`, `*.tfvars`; `README.md` atualizado; commits semânticos; zero credenciais; `cd tests && pytest -v` passando + screenshot.

## Regra de Entrega em 2 Repositórios

- **Fork de `implement_Moodle`:** contém todo o código, módulos Terraform, `docs/architecture-design.md`, `.kiro/specs/<modulo>/` e evidências (`screenshots/` ou `docs/img/`).
- **Fork de `devops_20262`:** contém **somente** `entregas/provaSegundoBi/SEU-RA/entrega.md` (apenas links para o fork do projeto), na branch `prova2/SEU-RA`, PR `[Prova P2] RA: SEU-RA - SEU NOME`. Qualquer arquivo extra nessa pasta bloqueia o PR.

## Invariantes Absolutos ("NUNCA FAZER")

- **Restrições do Learner Lab:** NUNCA declarar `resource` de `aws_iam_role`, `aws_iam_role_policy`, `aws_iam_instance_profile`, `aws_iam_user`, `aws_route53_*`, `aws_acm_*` ou `aws_cloudfront_*`. Use `LabInstanceProfile` / `LabRole` pré-existente, DNS público da EC2 e HTTP porta `80`.
- **Rede e Banco:** NUNCA configurar `publicly_accessible = true` no RDS; NUNCA abrir porta `5432` para `0.0.0.0/0` (somente `sg-app`); NUNCA usar menos de 2 AZs em `networking` ou `aws_db_subnet_group`.
- **Secrets e Git:** NUNCA hardcodear senhas, `AKIA*`/`ASIA*` ou tokens; NUNCA commitar `.env`, `.terraform/`, `*.tfvars`, `terraform.tfstate*`, `*.pem`, `*.key` ou `id_rsa`; NUNCA usar `git add -f` nesses arquivos; **NUNCA executar `git commit` automaticamente sem code review e autorização explícita do usuário** (e sempre fazer micro-commits atômicos separados por responsabilidade).
- **Arquivos Protegidos do Template:** NUNCA alterar `tests/`, apagar os 7 guias base de `docs/`, remover os 7 padrões obrigatórios de segurança do `.gitignore` ou quebrar `scripts/health-check.sh` e as 9 extensões PHP de `docker/Dockerfile`.
- **Operação AWS:** NUNCA iniciar `terraform apply` perto de expirar o token STS (> 3h); SEMPRE executar `terraform destroy` ao fim da sessão.

## Mapa de Customizações (`.agents/`)

- **Regras:** [01-project-standards.md](.agents/rules/01-project-standards.md) · [02-prohibitions-and-security.md](.agents/rules/02-prohibitions-and-security.md) · [03-git-and-commits.md](.agents/rules/03-git-and-commits.md)
- **Specs (sob demanda):** [challenge-requirements.md](.agents/specs/challenge-requirements.md) · [terraform-architecture-spec.md](.agents/specs/terraform-architecture-spec.md) · [cicd-and-testing-spec.md](.agents/specs/cicd-and-testing-spec.md) · [architecture-doc-spec.md](.agents/specs/architecture-doc-spec.md) · [plano-acao-p2.md](.agents/specs/plano-acao-p2.md)
- **Skills:** `dev-terraform-module`, `dev-docker-moodle`, `dev-cicd-workflows`, `dev-architecture-doc`, `qa-review` ([rubric-checklist.md](.agents/skills/qa-review/references/rubric-checklist.md)), `security-audit`, `git-commit-helper`, `deploy-and-verify`, `prepare-p2-submission`
