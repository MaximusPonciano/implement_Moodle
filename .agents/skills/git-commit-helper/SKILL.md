---
name: git-commit-helper
description: >-
  Use this skill when preparing, reviewing, splitting, or creating Git commits
  to enforce Conventional Commits, atomic changes, pre-commit security checks,
  and template protection rules.
---

# Assistente de Commit Seguro (`git-commit-helper`)

Procedimento para validar alterações, evitar exposição de secrets e gerar commits atômicos no padrão **Conventional Commits** definido em `.agents/rules/03-git-and-commits.md`.

## Passos de Execução

1. **Inspecionar estado atual:**
   - Execute `git status --short` e analise `git diff` / `git diff --cached`.
   - Verifique se há arquivos de escopos distintos misturados (ex.: módulos Terraform + workflows CI + `docs/architecture-design.md`); se houver, proponha dividir em commits atômicos separados.
2. **Gate de Proteção do Template e Secrets (Bloqueante):**
   - Confirme que nenhum arquivo em `tests/` ou documento base de `docs/` foi modificado indevidamente.
   - Confirme que nenhum arquivo `.env`, `*.tfvars`, `terraform.tfstate*`, `*.pem`, `*.key` ou `id_rsa` está untracked fora do `.gitignore` ou staged.
   - Varra o diff por padrões `AKIA[0-9A-Z]{16}`, `ASIA[0-9A-Z]{16}`, `PRIVATE KEY` ou senhas literais. Se encontrar qualquer ocorrência, **bloqueie o commit imediatamente** e alerte o usuário.
3. **Executar validações do escopo alterado:**
   - `terraform/`: `terraform fmt -check -recursive` e `terraform validate` (após `init -backend=false`).
   - `docker/`: `docker compose -f docker/docker-compose.yml config --quiet`.
   - `.github/workflows/`: checagem YAML e presença de `name:` + comentário em todo step `run:`.
   - `docs/architecture-design.md`: zero `<!-- TODO: -->` e 7 títulos H2 preservados.
4. **Redigir mensagem em Conventional Commits:**
   - Formato: `<tipo>(<escopo>): <descrição imperativa curta>` (máx. 72 chars no assunto, sem ponto final).
   - Tipos: `feat`, `fix`, `docs`, `ci`, `refactor`, `test`, `security`, `chore`.
   - Escopos: `terraform`, `networking`, `compute`, `database`, `user-data`, `docker`, `ci`, `docs`, `arch`, `scripts`, `agents`.
5. **Aguardar code review e aprovação explícita antes de commitar (Bloqueante):**
   - **NUNCA** rode `git commit` sem autorização explícita do usuário após o code review.
   - Apresente os arquivos alterados, a divisão em **micro-commits atômicos** (nunca commitar tudo de uma vez) e as mensagens propostas; só execute `git add` seletivo (nunca `git add -f` em arquivos sensíveis) e `git commit -m "..."` depois que o usuário aprovar.
