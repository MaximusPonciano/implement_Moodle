---
name: qa-review
description: >-
  Use this skill when performing code review, QA validation, or readiness checks
  on the repository against the official Prova P2 rubric, Kiro deliverables,
  template protection rules, and pytest suite.
---

# Revisão de Código e QA (`qa-review` — Prova P2)

Executa inspeção técnica completa do fork `implement_Moodle` (e, quando aplicável, da pasta de entrega em `devops_20262`) contra os 6 entregáveis oficiais da Prova P2 (`100%` = `5,0 pontos`).

## Referências Obrigatórias

- Leia [rubric-checklist.md](./references/rubric-checklist.md) antes de pontuar os achados.
- Consulte `.agents/rules/01-project-standards.md`, `.agents/rules/02-prohibitions-and-security.md` e `.agents/specs/cicd-and-testing-spec.md`.

## Etapas da Revisão

1. **Verificar proteção do template:**
   - Execute `git status` e `git diff --name-only` confirmando que `tests/` e os 7 guias base de `docs/` não foram alterados.
2. **Validar Gate Eliminatório (`docs/architecture-design.md`):**
   - Confirme existência de `docs/architecture-design.md`, os 7 H2 obrigatórios, zero `<!-- TODO:` e presença do diagrama + custos.
3. **Executar verificações automatizadas disponíveis:**
   - **Testes do template:** `cd tests && pytest -v` (se disponível).
     - *Nota sobre `test_todo_comments.py`:* caso falhe por ausência de `# TODO:` em `.tf`/`.sh` já finalizados, aponte claramente que é artefato do teste de template e oriente adicionar comentário `# TODO: (Opcional) ...` sem alterar `tests/`.
   - **Terraform (se `terraform/` existir):** `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate`.
   - **Docker:** `docker compose -f docker/docker-compose.yml config --quiet` e `hadolint` (se disponível).
   - **Workflows:** parsing YAML + checagem de `terraform-plan.yml` (gatilho `pull_request`, `aws-session-token`, comentário na PR, `exit != 0`).
4. **Conferir entregas específicas da Prova P2:**
   - `networking` (≥ 2 subnets públicas + ≥ 2 privadas em 2 AZs, `sg-app`, `sg-db`), `compute` (`LabInstanceProfile`/`LabRole`, `user_data.sh`, `public_ip`/`public_dns`), `database` (`publicly_accessible = false`, outputs para `compute`).
   - Kiro Spec em `.kiro/specs/<modulo>/` (`Requirements`, `Design`, `Tasks`) + `.gitignore` permitindo `!.kiro/specs/` e ignorando `.terraform/`.
   - `README.md` atualizado e screenshots de evidência presentes em `screenshots/` ou `docs/img/`.
   - Auditoria de secrets (`git ls-files` e busca por `AKIA`/`ASIA`/senhas literais).

## Formato Obrigatório do Relatório de QA

1. **Gate Eliminatório:** `APROVADO` ou `REPROVADO`.
2. **Verificações Executadas:** comando, escopo e resultado real (`PASS`/`FAIL`/`SKIP`/`INDISPONÍVEL`).
3. **Achados por Severidade (`BLOQUEANTE`, `ALTO`, `MÉDIO`, `BAIXO`):** arquivo/linha, evidência e correção.
4. **Estimativa na Rubrica Prova P2 (`100%` / `5,0 pts`):** tabela com os 6 entregáveis.
5. **Próximos Passos Priorizados.**
