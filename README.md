# Moodle Docker AWS Challenge

Este repositório contém a solução completa do **Moodle Docker AWS Challenge** (Prova P2 — DevOps ADS 2026.2), combinando containerização local com Docker, infraestrutura como código modular com Terraform na AWS (AWS Academy Learner Lab), pipeline CI/CD no GitHub Actions, desenho técnico de arquitetura e Spec/Workflow no Kiro.

→ **[Leia o enunciado do desafio](CHALLENGE.md)** | **[Desenho Técnico de Arquitetura](docs/architecture-design.md)**

## Pré-requisitos

Antes de executar o projeto localmente ou provisionar na AWS, verifique se possui as ferramentas abaixo instaladas e configuradas:

| Ferramenta | Versão mínima | Observação |
|---|---|---|
| [Docker Engine](https://docs.docker.com/get-docker/) | 24.x | Inclui o Docker Compose v2 (`docker compose`) |
| [Terraform](https://developer.hashicorp.com/terraform/install) | 1.5+ | Provider AWS `~> 5.0` |
| [AWS CLI](https://aws.amazon.com/cli/) | 2.x | Para configurar credenciais temporárias do Learner Lab |
| [Git](https://git-scm.com/) | 2.x | Para versionamento e entrega via Pull Request |
| [Python](https://www.python.org/) | 3.8+ | Para rodar a suíte de testes (`pytest` + `hypothesis` + `pyyaml`) |
| Conta AWS Academy Learner Lab | — | Credenciais temporárias (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`) |
| [Kiro IDE](https://kiro.dev/) *(opcional)* | 1.x | Utilizado para a Spec em `.kiro/specs/compute/` e execução de Kiro Workflows |

> O ambiente **AWS Academy Learner Lab** fornece credenciais temporárias com validade aproximada de 4 horas e permissões restritas (sem criação de `aws_iam_role`, Route 53, ACM ou CloudFront). Consulte [`docs/aws-learn-lab-setup.md`](docs/aws-learn-lab-setup.md) para configurá-las em `~/.aws/credentials`.

---

## Estrutura do Repositório

```text
.
├── .github/
│   └── workflows/                       # Pipelines de CI/CD (GitHub Actions)
│       ├── docker-lint.yml              #   - Lint do Dockerfile (hadolint) + docker compose config
│       ├── health-check.yml             #   - Health check manual (workflow_dispatch)
│       ├── terraform-plan.yml           #   - Terraform init, validate e plan em pull_request (com comentário na PR)
│       └── terraform-validate.yml       #   - terraform fmt -check + terraform validate
├── .kiro/
│   └── specs/
│       └── compute/                     # Kiro Spec do módulo compute (requirements, design, tasks)
├── docker/                              # Ambiente Docker local (Moodle 4.1 + PostgreSQL 15)
│   ├── .env.example                     #   - Variáveis de ambiente documentadas (sem segredos reais)
│   ├── Dockerfile                       #   - Imagem Moodle customizada (extensões PHP obrigatórias + pgsql)
│   └── docker-compose.yml               #   - Orquestra Moodle + PostgreSQL 15 com healthcheck e volumes
├── docs/                                # Documentação do desafio e entrega de arquitetura
│   ├── architecture-design.md           #   - Desenho técnico de arquitetura da solução (entrega obrigatória)
│   ├── architecture-design-template.md  #   - Template original do desafio (preservado)
│   ├── architecture.md                  #   - Arquitetura de referência
│   ├── aws-learn-lab-setup.md           #   - Credenciais e limitações do Learner Lab
│   ├── evaluation-rubric.md             #   - Rubrica de avaliação
│   ├── img/                             #   - Imagens da documentação base
│   ├── security-practices.md            #   - Boas práticas de segurança
│   ├── terraform-guide.md               #   - Guia dos comandos Terraform
│   └── troubleshooting.md               #   - Problemas comuns e soluções
├── screenshots/                         # Evidências visuais (Docker, Terraform, AWS, Actions, Kiro, pytest)
├── scripts/
│   └── health-check.sh                  # Verificação automatizada de saúde do Moodle
├── terraform/                           # Infraestrutura como Código (AWS)
│   ├── main.tf                          #   - Orquestração dos módulos networking, database e compute
│   ├── variables.tf                     #   - Variáveis de entrada (credenciais e chave SSH como sensitive)
│   ├── outputs.tf                       #   - Outputs da VPC, subnets, SGs, RDS e EC2 (public_ip/public_dns)
│   ├── versions.tf                      #   - Versões do Terraform e provider AWS ~> 5.0
│   ├── terraform.tfvars.example         #   - Exemplo seguro de variáveis locais (copiar para terraform.tfvars)
│   ├── backend.tf.example               #   - Exemplo de backend remoto S3 (opcional)
│   └── modules/
│       ├── networking/                  #   - VPC, 2 subnets públicas, 2 privadas, IGW, Route Tables e SGs
│       ├── database/                    #   - DB Subnet Group (2 AZs) e RDS PostgreSQL 15 privado
│       └── compute/                     #   - EC2 t3.micro (AL2023), LabInstanceProfile, key pair e user_data.sh
├── tests/                               # Testes automatizados de estrutura e propriedades (pytest + Hypothesis)
├── .gitignore                           # Ignora .env, .terraform/, *.tfstate*, terraform.tfvars, *.pem, .venv/
├── CHALLENGE.md                         # Objetivos, entregas e critérios do desafio
├── pyproject.toml                       # Configuração do projeto e dependências de teste
└── README.md                            # Este arquivo
```

---

## Ambiente Docker Local

O stack local sobe o Moodle 4.1 com Apache/PHP e PostgreSQL 15 usando volumes persistentes e `depends_on` com `service_healthy`:

```bash
# 1. Entre no diretório docker/
cd docker

# 2. Crie seu arquivo .env local (git-ignored) a partir do exemplo e defina senhas fortes
cp .env.example .env

# 3. Construa a imagem e suba os contêineres em background
docker compose up -d --build

# 4. Acompanhe o status e acesse o Moodle no navegador
docker compose ps
# → http://localhost:8080
```

> O `docker-compose.yml` carrega `.env.example` como base e `.env` como override opcional (`required: false`), garantindo que o CI (`docker compose config --quiet`) funcione sem expor segredos e que suas senhas locais prevaleçam em execução.

Comandos úteis:

```bash
docker compose ps              # Verifica o status e healthcheck dos contêineres
docker compose logs -f moodle  # Acompanha os logs do Moodle
docker compose down            # Para e remove os contêineres (mantém volumes)
docker compose down -v         # Para e remove contêineres e volumes (apaga dados)
```

### Health Check

Valide o ambiente (local ou na AWS) com o script oficial:

```bash
./scripts/health-check.sh http://localhost:8080
```

O script valida em até 3 tentativas (intervalo de 30s): **(a)** HTTP 200 na URL raiz, **(b)** HTTP 200 em `/login/index.php` e **(c)** presença da string `Moodle` no HTML, retornando `exit 0` quando saudável.

---

## Infraestrutura AWS com Terraform

A infraestrutura em `terraform/` é organizada em 3 módulos reutilizáveis compatíveis com o **AWS Academy Learner Lab**:

| Módulo | Recursos Provisionados |
|---|---|
| **`networking`** | VPC `10.0.0.0/16` (DNS enabled), 2 subnets públicas (`us-east-1a`/`us-east-1b`), 2 subnets privadas (`us-east-1a`/`us-east-1b`), Internet Gateway, Route Table pública, `sg-app` (HTTP `80` aberto + SSH `22` restrito ao CIDR configurado) e `sg-db` (PostgreSQL `5432` exclusivamente a partir de `sg-app`) |
| **`database`** | `aws_db_subnet_group` nas 2 subnets privadas e `aws_db_instance` PostgreSQL 15 (`db.t3.micro`, 20 GB `gp2`, `publicly_accessible = false`, `skip_final_snapshot = true`) |
| **`compute`** | Instância EC2 `t3.micro` (Amazon Linux 2023), `data.aws_iam_instance_profile` apontando para `LabInstanceProfile` (sem criar IAM Role), `aws_key_pair`, volume raiz 20 GB `gp3` criptografado e bootstrap via `user_data.sh` (swap 2 GB, Docker Engine, Compose v2 e Moodle 4.1 na porta `80`) |

### Passo a passo para aplicar o Terraform

1. **Configure as credenciais temporárias do AWS Academy Learner Lab** em `~/.aws/credentials` (incluindo `aws_session_token`) e valide:
   ```bash
   aws sts get-caller-identity
   ```
2. **Crie o arquivo de variáveis local (`terraform/terraform.tfvars`, git-ignored)** a partir do exemplo:
   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars
   ```
   Preencha `db_username`, `db_password`, `ec2_public_key` (chave pública SSH, ex.: `~/.ssh/labsuser.pub`) e `ssh_allowed_cidr` (seu IP público `/32`).
3. **Inicialize, valide, planeje e aplique:**
   ```bash
   terraform init
   terraform fmt -check -recursive
   terraform validate
   terraform plan
   terraform apply
   ```
4. **Destrua os recursos ao finalizar os testes** (evita consumo desnecessário de créditos do Learner Lab):
   ```bash
   terraform destroy
   ```

### Como obter a URL pública do Moodle

Após o término do `terraform apply` (aguarde ~5 a 8 minutos para o `user_data.sh` finalizar o build da imagem Docker e subir o Moodle na EC2), obtenha o DNS público diretamente pelos outputs do Terraform:

```bash
cd terraform
terraform output -raw ec2_public_dns
# Saída de exemplo: ec2-XX-XX-XX-XX.compute-1.amazonaws.com
```

Acesse no navegador:

```text
http://<valor-de-ec2_public_dns>
```

Você também pode validar automaticamente via script de health check:

```bash
./scripts/health-check.sh "http://$(terraform -chdir=terraform output -raw ec2_public_dns)"
```

> **Dica de diagnóstico na EC2:** conecte-se via SSH (`ssh -i ~/.ssh/labsuser.pem ec2-user@<ec2_public_dns>`) e acompanhe o provisionamento com `sudo tail -f /var/log/user-data.log`.

---

## CI/CD

Os pipelines em `.github/workflows/` automatizam qualidade e validação de infraestrutura:

| Workflow | Gatilho | O que faz |
|---|---|---|
| [`terraform-validate.yml`](.github/workflows/terraform-validate.yml) | `push` / `pull_request` em `main` | Executa `terraform fmt -check` e `terraform validate` |
| [`docker-lint.yml`](.github/workflows/docker-lint.yml) | `push` / `pull_request` em `main` | Executa `hadolint` no `docker/Dockerfile` e `docker compose config --quiet` |
| [`terraform-plan.yml`](.github/workflows/terraform-plan.yml) | `pull_request` em `main` e `workflow_dispatch` | Autentica na AWS (com `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` e `AWS_SESSION_TOKEN`), roda `init`, `validate` e `plan -no-color`, publica o resumo como comentário na PR e falha com código de saída diferente de zero em caso de erro |
| [`health-check.yml`](.github/workflows/health-check.yml) | `workflow_dispatch` (input `moodle_url`) | Executa `scripts/health-check.sh` contra a URL informada |

---

## Documentação e Kiro

| Documento / Artefato | Descrição |
|---|---|
| [`docs/architecture-design.md`](docs/architecture-design.md) | Desenho técnico de arquitetura da solução (diagramas Mermaid, justificativas, segurança, escalabilidade e estimativa de custo na AWS) |
| [`.kiro/specs/compute/`](.kiro/specs/compute/) | Kiro Spec do módulo `compute` (`requirements.md`, `design.md` e `tasks.md`) |
| [`screenshots/`](screenshots/) | Evidências visuais de todos os entregáveis (Docker, Terraform, AWS, GitHub Actions, Kiro Workflow e `pytest`) |
| [`docs/aws-learn-lab-setup.md`](docs/aws-learn-lab-setup.md) | Configuração das credenciais temporárias e limitações do Learner Lab |
| [`docs/terraform-guide.md`](docs/terraform-guide.md) | Guia de referência dos comandos Terraform |
| [`docs/security-practices.md`](docs/security-practices.md) | Boas práticas de segurança aplicadas |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | Solução de problemas comuns |
| [`docs/evaluation-rubric.md`](docs/evaluation-rubric.md) | Rubrica oficial de avaliação |

---

## Testes

Os testes validam a estrutura e as propriedades de segurança/qualidade do repositório com **pytest** + **Hypothesis** (sem necessidade de recursos ativos na AWS):

```bash
# Instale as dependências em um ambiente virtual (recomendado)
python -m venv .venv
# Linux/macOS: source .venv/bin/activate
# Windows PowerShell: .\.venv\Scripts\Activate.ps1
pip install pytest hypothesis pyyaml

# Execute toda a suíte a partir da pasta tests/
cd tests
python -m pytest -v
```

Resultado esperado: **64 passed, 0 failed**.
