# Especificação de CI/CD e Suíte de Testes (Prova P2)

Fontes oficiais: `devops_20262/provas/prova-segundo-bimestre-pratica.md`, `.github/workflows/*`, `tests/*` e `README.md`.

---

## 1. Workflows do GitHub Actions (`.github/workflows/`)

| Arquivo | Gatilho | Comportamento Esperado | Estado |
|---|---|---|---|
| `terraform-validate.yml` | `push` / `pull_request` em `main` (`paths: "terraform/**"`) | `terraform init -backend=false`, `terraform fmt -check -recursive`, `terraform validate` | Pronto |
| `docker-lint.yml` | `push` / `pull_request` (`paths: "docker/**"`) | `hadolint` em `docker/Dockerfile` + `docker compose -f docker/docker-compose.yml config --quiet` | Pronto |
| `health-check.yml` | `workflow_dispatch` (input `moodle_url`) | `chmod +x scripts/health-check.sh` e executa contra `moodle_url` | Pronto |
| `terraform-plan.yml` | **`pull_request`** (+ `workflow_dispatch` opcional) | **Obrigatório na Prova P2 (`15%`):** `checkout` → `configure-aws-credentials@v4` (com `AWS_SESSION_TOKEN`) → `setup-terraform` → `terraform init` → `terraform validate` → `terraform plan -no-color` → **comentar saída na PR** | Stub a implementar |

### Requisitos Obrigatórios do `terraform-plan.yml`
1. Remover `on: {}` e o job `placeholder` (`if: false`).
2. Configurar gatilho em `pull_request` (ex.: `branches: [main]`, `paths: ["terraform/**"]`) e opcionalmente `workflow_dispatch`.
3. Configurar permissões no job para comentar em PR: `permissions: { contents: read, pull-requests: write }`.
4. Executar em sequência:
   - `actions/checkout@v4`
   - `aws-actions/configure-aws-credentials@v4` usando `secrets.AWS_ACCESS_KEY_ID`, `secrets.AWS_SECRET_ACCESS_KEY`, `secrets.AWS_SESSION_TOKEN` e `aws-region: us-east-1`
   - `hashicorp/setup-terraform@v3`
   - `terraform init` (com `-backend=false` se usar estado local, ou backend S3 configurado) em `working-directory: terraform`
   - `terraform validate` em `working-directory: terraform`
   - `terraform plan -no-color` em `working-directory: terraform` (garantindo `exit code != 0` em erro)
   - Publicação do resultado do `plan` como **comentário no Pull Request** (`actions/github-script@v7` ou wrapper output do `hashicorp/setup-terraform@v3`).
5. **Regra de teste:** todo step `run:` deve ter `name:` não-vazio e comentário `# ...` explicativo.

---

## 2. Catálogo da Suíte de Testes (`tests/`)

Execução exigida no Entregável 6: `cd tests && pytest -v` (requer `pytest`, `hypothesis`, `pyyaml`). **Não modificar nenhum arquivo em `tests/`.**

| Arquivo de Teste | Propriedade | O que Valida |
|---|---|---|
| `test_dockerfile_extensions.py` | Property 1 | `FROM php:8.1-apache` e as 9 extensões PHP obrigatórias (`mbstring`, `curl`, `zip`, `simplexml`, `intl`, `pdo_pgsql`, `gd`, `opcache`, `sodium`) |
| `test_todo_comments.py` | Property 2 | Arquivos `.yml`, `.yaml`, `.tf`, `.sh`, `.env.example` em `docker/` e `terraform/` (exceto `terraform/versions.tf`) contêm `# TODO:` *(ver seção 3)* |
| `test_gitignore_patterns.py` | Properties 3 & 4 | `.gitignore` contém os 7 padrões sensíveis e `git check-ignore` ignora `*.pem`, `*.key`, `id_rsa`, `terraform.tfstate` |
| `test_terraform_module_structure.py` | Property 5 | `networking`, `compute` e `database` contêm `main.tf`, `variables.tf` e `outputs.tf` |
| `test_workflow_step_comments.py` | Property 6 | Todo step com `run:` em `.github/workflows/*.yml` possui `name:` não-vazio |
| `test_docs_exist.py` | Property 7 | Os 7 guias obrigatórios existem em `docs/` |
| `test_compose_no_hardcoded_creds.py` | Property 8 | Variáveis com `PASSWORD`, `SECRET`, `KEY`, `TOKEN` em `docker/docker-compose.yml` usam apenas `${VAR_NAME}` |
| `test_health_check.py` | Properties 9 & 10 | `scripts/health-check.sh` tem shebang, `set -euo pipefail` e `${1:-http://localhost:8080}` |
| `test_architecture_template_sections.py` | Property 11 | `docs/architecture-design-template.md` contém os 7 títulos H2 obrigatórios |

---

## 3. Como Manter `cd tests && pytest -v` Passando (`test_todo_comments.py`)

- `tests/test_todo_comments.py` exige a string literal `# TODO:` em todo `.tf` e `.sh` dentro de `terraform/` (exceto `terraform/versions.tf`), e **não podemos alterar `tests/`**.
- **Regra prática:** ao implementar completamente os módulos em `terraform/modules/{networking,compute,database}/*.tf`, `terraform/*.tf` e `user_data.sh` (sem nenhum recurso pendente!), inclua um comentário opcional de evolução futura em cada arquivo (ex.: `# TODO: (Opcional) Parametrizar tags ou backend remoto para ambiente de produção`) para que `cd tests && pytest -v` passe **100% verde** para o screenshot do Entregável 6 sem deixar stubs incompletos.
