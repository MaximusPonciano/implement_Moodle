# Checklist Detalhado de QA — Prova P2 (`5,0 pontos` = `100%`)

Baseado em `devops_20262/provas/prova-segundo-bimestre-pratica.md`, `CHALLENGE.md` e `tests/`.

---

## Gate Eliminatório (Verificação Inicial)

| Item | Condição de Aprovação | Impacto se Falhar |
|---|---|---|
| `docs/architecture-design.md` | Existe no fork, possui os 7 H2 obrigatórios e zero `<!-- TODO: -->` | **ZERA A PARTE PRÁTICA** |
| Pasta no repo `devops_20262` | `entregas/provaSegundoBi/SEU-RA/` contém **somente `entrega.md`** | **PR BLOQUEADO AUTOMATICAMENTE** |

---

## Pontuação Oficial por Entregável (`100%`)

### Entregável 1 — Ambiente Docker Local (`15%`)
- [ ] `docker compose -f docker/docker-compose.yml config --quiet` passa sem erro
- [ ] `docker compose up -d` sobe `db` e `moodle`; `http://localhost:8080` acessível
- [ ] `.env` real não commitado (coberto pelo `.gitignore`)
- [ ] Screenshot do Moodle + status dos containers salvo no fork

### Entregável 2 — Infraestrutura Terraform (`30%`)
- [ ] (`10%`) **Módulo `networking`:** VPC documentada, ≥ 2 subnets públicas + ≥ 2 subnets privadas em AZs distintas, IGW, route table pública, `sg-app` (HTTP 80 + SSH 22 restrito) e `sg-db` (`5432` somente do `sg-app`)
- [ ] (`10%`) **Módulo `compute`:** EC2 (`t3.micro` ou variável), AMI AL2023/Ubuntu, `iam_instance_profile` (`LabInstanceProfile` / `LabRole`, sem criar IAM role), `user_data.sh` subindo Docker + Compose + Moodle no boot, outputs `public_ip` e `public_dns`
- [ ] (`10%`) **Módulo `database`:** RDS PostgreSQL 15 `db.t3.micro`, `publicly_accessible = false`, DB Subnet Group ≥ 2 AZs, parâmetros de conexão expostos como outputs (`sensitive = true` nos sensíveis)
- [ ] Screenshots de `terraform fmt -check -recursive`, `terraform validate` e `terraform plan` salvos no fork

### Entregável 3 — Documento de Arquitetura (`15%` — Eliminatório)
- [ ] `docs/architecture-design.md` presente, 7 H2 intactos, zero `<!-- TODO: -->`
- [ ] Diagrama coerente (VPC, subnets públicas/privadas, EC2, RDS, SGs, fluxo `Internet → IGW → EC2 → RDS`)
- [ ] Descrição dos componentes, justificativas de segurança e estimativa de custo (AWS Pricing Calculator / Learner Lab)

### Entregável 4 — Workflows de CI/CD (`15%`)
- [ ] `.github/workflows/terraform-plan.yml` implementado (sem `placeholder`/`if: false`), disparando em `pull_request`
- [ ] Usa `aws-actions/configure-aws-credentials@v4` com `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`
- [ ] Executa `terraform init`, `terraform validate`, `terraform plan -no-color` e publica comentário na PR (falha com exit != 0 em erro)
- [ ] Screenshot da execução verde na aba **Actions** salvo no fork

### Entregável 5 — Kiro e Kiro Workflows (`15%`)
- [ ] (`8%`) **Kiro Spec:** salva em `.kiro/specs/<nome-do-modulo>/` no fork com `Requirements`, `Design` e `Tasks` (≥ 1 concluída); `.gitignore` permite `!.kiro/specs/`
- [ ] (`7%`) **Kiro Workflow:** screenshot do workflow em execução/concluído salvo no fork + descrição (2–5 linhas) no `entrega.md`

### Entregável 6 — Organização, Documentação e Boas Práticas (`10%`)
- [ ] `.gitignore` cobre `.terraform/`, `.env`, `*.tfstate`, `*.tfstate.backup`, `*.tfvars`, `*.pem`, `*.key`, `id_rsa`
- [ ] `README.md` atualizado com pré-requisitos, ambiente local, Terraform apply e como obter a URL pública do Moodle
- [ ] Commits semânticos (Conventional Commits) no histórico
- [ ] Zero credenciais ou senhas em texto literal
- [ ] `cd tests && pytest -v` passando 100% + screenshot salvo no fork

---

## Classificação de Severidade de Achados

- **BLOQUEANTE:** `docs/architecture-design.md` ausente/incompleto (eliminatório), arquivos extras além de `entrega.md` na entrega em `devops_20262`, credencial exposta, `.env`/`.terraform/`/`*.tfvars`/`*.tfstate` rastreado, recurso IAM/Route53/ACM/CloudFront criado, RDS público ou `sg-db` 5432 aberto para `0.0.0.0/0`, alteração indevida em `tests/`.
- **ALTO:** Falha em `terraform validate`/`fmt`/`plan`, menos de 2 subnets públicas ou 2 privadas, `terraform-plan.yml` sem trigger de PR ou sem comentário na PR, ausência de Kiro Spec ou Kiro Workflow, falha em `cd tests && pytest -v`.
- **MÉDIO:** Screenshot faltando no fork, `README.md` desatualizado, `ssh_allowed_cidr` sem restrição/aviso, ausência de `name:`/`#` em step `run:`.
- **BAIXO:** Melhorias de tags, descrições ou clareza de texto no `entrega.md`.
