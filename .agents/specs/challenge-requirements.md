# Especificação dos Requisitos da Prova P2 (`prova-segundo-bimestre-pratica.md`)

Fontes oficiais: `devops_20262/provas/prova-segundo-bimestre-pratica.md`, `CHALLENGE.md`, `README.md` e `docs/evaluation-rubric.md`.

---

## 1. Peso na Nota e Entregáveis Oficiais

Esta parte prática corresponde a **50% da nota da Prova do 2º Bimestre (`5,0 pontos`)**.

| # | Entregável | Peso | Critérios Detalhados |
|:-:|---|:---:|---|
| 1 | **Ambiente Docker local validado** | `15%` | `docker compose up -d` em `docker/`, acesso em `http://localhost:8080`, `.env` fora do Git, screenshot do Moodle + status dos containers |
| 2 | **Infraestrutura Terraform completa** | `30%` | `networking` (`10%`), `compute` (`10%`), `database` (`10%`) + `user_data.sh` + screenshots de `terraform fmt -check -recursive`, `terraform validate` e `terraform plan` |
| 3 | **Documento de arquitetura** | `15%` | ⚠️ **OBRIGATÓRIO ELIMINATÓRIO** — `docs/architecture-design.md` completo (ausência zera a nota prática) |
| 4 | **Workflows de CI/CD** | `15%` | `terraform-plan.yml` rodando a cada Pull Request (`init`, `validate`, `plan -no-color`, comentário na PR, exit != 0 em erro) + screenshot na aba Actions |
| 5 | **Uso do Kiro e Kiro Workflows** | `15%` | **Kiro Spec (`8%`)** em `.kiro/specs/<modulo>/` (`Requirements`, `Design`, `Tasks` com ≥1 concluída) + **Kiro Workflow (`7%`)** com screenshot e resumo (2–5 linhas) |
| 6 | **Organização e boas práticas** | `10%` | `.gitignore` cobrindo `.terraform/`, `.env`, `*.tfstate*`, `*.tfvars`; `README.md` atualizado; commits semânticos; zero credenciais; `cd tests && pytest -v` passando + screenshot |
| | **Total** | **100%** | Equivale a **5,0 pontos** na prova |

---

## 2. Matriz de Evidências (Screenshots no Fork `implement_Moodle`)

Salvar em `screenshots/` ou `docs/img/` no fork do projeto:

1. Moodle rodando em `http://localhost:8080` com status dos containers (`docker compose ps`).
2. Saída de `terraform fmt -check -recursive`, `terraform validate` e `terraform plan` sem erros.
3. Execução com sucesso do workflow `terraform-plan.yml` na aba **Actions** (e comentário na PR).
4. Interface do **Kiro Workflow** em execução ou concluído.
5. Execução de `cd tests && pytest -v` passando 100%.

---

## 3. Regra de Entrega em Dois Repositórios

| Repositório | O que deve conter | Regra / Bloqueio |
|---|---|---|
| **Fork de `implement_Moodle`** | Código Terraform, `user_data.sh`, `docs/architecture-design.md`, `.github/workflows/terraform-plan.yml`, `.kiro/specs/<modulo>/`, `README.md` atualizado, `screenshots/` | Branch de trabalho (ex.: `feature/terraform-aws`) + PR no próprio fork para evidenciar o workflow `terraform-plan.yml` |
| **Fork de `devops_20262`** | **Somente** `entregas/provaSegundoBi/SEU-RA/entrega.md` com links diretos para o fork do projeto | Branch `prova2/SEU-RA`; commit `feat(prova2): entrega - SEU NOME (RA: SEU-RA)`; PR `[Prova P2] RA: SEU-RA - SEU NOME`. **PRs com arquivos extras são bloqueados automaticamente.** |

---

## 4. O que o Template Entrega vs. Proteções

- **Preservar intactos:** `tests/` (não modificar), os 7 guias base em `docs/`, `scripts/health-check.sh` (`set -euo pipefail`, `${1:-http://localhost:8080}`), `docker/Dockerfile` (`FROM php:8.1-apache`, 9 extensões PHP obrigatórias) e os 7 padrões de segurança do `.gitignore`.
- **Ajustes permitidos no `.gitignore`:** garantir `.terraform/` ignorado e liberar `!.kiro/specs/` para versionar a Spec do Kiro exigida no Entregável 5.
- **Atualizar `README.md`:** incluir pré-requisitos, instruções para subir o ambiente local, instruções para aplicar o Terraform e como obter a URL pública do Moodle.

---

## 5. Estratégia de IA e Transparência (Antigravity + Kiro)

- **Fluxo adotado:** desenvolvimento principal no **Antigravity** (com `.agents/`) + uso pontual e real do **Kiro** para produzir/revisar `.kiro/specs/<modulo>/` e capturar o screenshot oficial do **Kiro Workflow**.
- **Documentação exigida (sem transcrição de chat):** **não** é necessário exportar nem anexar histórico/transcrição de conversas com IA. A transparência exigida pela prova é atendida exclusivamente por:
  1. **Descrição de 2 a 5 linhas** em `### Entregável 5 — Kiro e Kiro Workflows` no `entrega.md` (o que o workflow executou, o que foi gerado pela IA, o que foi ajustado manualmente e qual problema ajudou a resolver);
  2. **Declaração em `## Ferramentas de IA utilizadas`** no `entrega.md` informando **Antigravity** e **Kiro**.
