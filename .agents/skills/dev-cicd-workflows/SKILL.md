---
name: dev-cicd-workflows
description: >-
  Use this skill when implementing the .github/workflows/terraform-plan.yml stub
  with PR comments or maintaining GitHub Actions workflows in .github/workflows/.
---

# Desenvolvimento de Workflows CI/CD (Prova P2)

Procedimento para implementar `.github/workflows/terraform-plan.yml` (Entregável 4 — `15%` da Prova P2) e manter os demais workflows conformes aos testes.

## Pré-leitura Obrigatória

1. Leia `.agents/specs/cicd-and-testing-spec.md`.
2. Verifique `.github/workflows/terraform-plan.yml` e `tests/test_workflow_step_comments.py`.

## Requisitos Obrigatórios do `terraform-plan.yml`

1. **Gatilhos e permissões:**
   - Remova `on: {}` e o job `placeholder` (`if: false`).
   - Dispare em **`pull_request`** (para `main`, opcionalmente filtrando `terraform/**`) e mantenha `workflow_dispatch` opcional.
   - Conceda `permissions: { contents: read, pull-requests: write }` para publicar o comentário do plano na PR.
2. **Steps obrigatórios:**
   - `actions/checkout@v4`
   - `aws-actions/configure-aws-credentials@v4` com `secrets.AWS_ACCESS_KEY_ID`, `secrets.AWS_SECRET_ACCESS_KEY`, `secrets.AWS_SESSION_TOKEN` e `aws-region: us-east-1`
   - `hashicorp/setup-terraform@v3`
   - `terraform init` (em `working-directory: terraform`)
   - `terraform validate` (em `working-directory: terraform`)
   - `terraform plan -no-color` (em `working-directory: terraform`, garantindo `exit code != 0` se houver erro)
   - Publicação da saída do `plan` como **comentário na PR** (via `actions/github-script@v7` ou output do `hashicorp/setup-terraform@v3`, quando `github.event_name == 'pull_request'`).
3. **Documentação de steps (obrigatório em todos os workflows):**
   - Todo step com `run:` DEVE ter `name:` não-vazio e comentário `# ...` explicativo.
   - Não altere `tests/test_workflow_step_comments.py`.

## Validação Obrigatória

1. Valide a sintaxe YAML de todos os workflows:
   ```bash
   python -c "import glob, yaml; [yaml.safe_load(open(f, encoding='utf-8')) for f in glob.glob('.github/workflows/*.yml')]; print('YAML OK')"
   ```
2. Execute `cd tests && pytest test_workflow_step_comments.py -v`.
3. Após push e abertura de Pull Request no fork, capture **screenshot da execução verde na aba Actions** (e do comentário gerado na PR) para o Entregável 4.
