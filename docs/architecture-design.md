# Design de Arquitetura — Moodle Docker AWS Challenge

> **Projeto:** Moodle Docker AWS Challenge (Prova P2 — Disciplina de DevOps, ADS 2026.2)  
> **Região AWS:** `us-east-1` (N. Virginia — AWS Academy Learner Lab)  
> **Infraestrutura como Código:** Terraform `>= 1.5` · Provider `hashicorp/aws ~> 5.0`

---

## Visão Geral

Esta solução disponibiliza a plataforma de e-learning **Moodle 4.1+** em dois ambientes consistentes: um **ambiente local containerizado** via Docker Compose (Moodle sobre `php:8.1-apache` + PostgreSQL 15, acessível em `http://localhost:8080`) e um **ambiente em nuvem na AWS** provisionado integralmente via **Terraform** na região `us-east-1` do AWS Academy Learner Lab.

A infraestrutura AWS é organizada em **três módulos Terraform independentes** (`networking`, `database` e `compute`) orquestrados pelo módulo raiz em `terraform/`. A camada de rede cria uma VPC dedicada (`10.0.0.0/16`) segmentada em **duas subnets públicas** e **duas subnets privadas** distribuídas em duas Availability Zones (`us-east-1a` e `us-east-1b`), com controle de tráfego baseado no princípio do menor privilégio por meio dos Security Groups `moodle-challenge-sg-app` e `moodle-challenge-sg-db`.

A aplicação Moodle executa em contêiner Docker dentro de uma instância **EC2 `t3.micro`** (Amazon Linux 2023) na subnet pública, inicializada automaticamente via `user_data.sh` renderizado por `templatefile()`. O contêiner se conecta pela rede privada da VPC a um banco de dados gerenciado **Amazon RDS PostgreSQL 15** (`db.t3.micro`) hospedado exclusivamente nas subnets privadas (`publicly_accessible = false`). Todo o ciclo de validação de código é automatizado por pipelines no **GitHub Actions** (`docker-lint.yml`, `terraform-validate.yml`, `terraform-plan.yml` com comentário automático em Pull Requests e `health-check.yml`).

---

## Diagrama de Arquitetura

### Topologia de Rede e Componentes AWS

```mermaid
flowchart TD
    INTERNET["🌐 Internet (Usuários / Navegador)"]

    subgraph VPC["VPC — 10.0.0.0/16 (us-east-1)"]
        IGW["Internet Gateway<br/>moodle-challenge-igw"]
        RT["Route Table Pública<br/>0.0.0.0/0 → IGW"]

        subgraph AZ1["Availability Zone: us-east-1a"]
            subgraph PUB1["Subnet Pública 1 — 10.0.1.0/24"]
                SG_APP["Security Group: moodle-challenge-sg-app<br/>Ingress: TCP 80 (0.0.0.0/0)<br/>Ingress: TCP 22 (var.ssh_allowed_cidr /32)<br/>Egress: All (0.0.0.0/0)"]
                EC2["EC2 t3.micro (Amazon Linux 2023)<br/>moodle-challenge-ec2-moodle<br/>EBS 20 GB gp3 (encrypted)<br/>Swap 2 GB + Docker + Moodle 4.1 (:80)"]
            end

            subgraph PRIV1["Subnet Privada 1 — 10.0.11.0/24"]
                SG_DB["Security Group: moodle-challenge-sg-db<br/>Ingress: TCP 5432 ← somente sg-app<br/>Egress: All (0.0.0.0/0)"]
                RDS["RDS PostgreSQL 15 (db.t3.micro)<br/>moodle-challenge-db<br/>20 GB gp2 · Single-AZ<br/>publicly_accessible = false"]
            end
        end

        subgraph AZ2["Availability Zone: us-east-1b"]
            PUB2["Subnet Pública 2 — 10.0.2.0/24<br/>(Preparada para expansão / ALB)"]
            PRIV2["Subnet Privada 2 — 10.0.12.0/24<br/>(Obrigatória para DB Subnet Group em 2 AZs)"]
        end
    end

    PROFILE["IAM Instance Profile<br/>LabInstanceProfile (data source)<br/>Role vinculada: LabRole"]

    INTERNET -->|"HTTP :80"| IGW
    IGW --> RT
    RT --> PUB1
    RT --> PUB2
    PUB1 --> SG_APP
    SG_APP --> EC2
    EC2 -->|"PostgreSQL :5432 (rede privada)"| SG_DB
    SG_DB --> RDS
    RDS -.->|"aws_db_subnet_group (2 AZs)"| PRIV2
    EC2 -.->|"iam_instance_profile"| PROFILE
```

### Fluxo de Requisição (`Internet → IGW → EC2 → RDS`)

```mermaid
sequenceDiagram
    participant User as Navegador (Usuário)
    participant IGW as Internet Gateway
    participant EC2 as EC2 t3.micro (Docker + Moodle :80)
    participant RDS as RDS PostgreSQL 15 (:5432 Privado)

    User->>IGW: HTTP GET http://<ec2_public_dns> (porta 80)
    IGW->>EC2: Roteia via Route Table Pública e sg-app (:80)
    Note over EC2: Contêiner PHP 8.1 + Apache (extensões pdo_pgsql e pgsql)
    EC2->>RDS: Consulta SQL TCP :5432 (permitida por sg-db ← sg-app)
    RDS-->>EC2: Retorno dos dados (subnet privada, sem IP público)
    EC2-->>User: HTTP 200 OK + Interface Moodle
```

---

## Decisões de Design

| Componente / Aspecto | Escolha | Justificativa Técnica |
|---|---|---|
| **Tipo de instância EC2** | `t3.micro` (parametrizável via `var.ec2_instance_type`) + swap de 2 GB no `user_data.sh` | Atende diretamente à especificação da prova com custo mínimo no crédito do AWS Academy Learner Lab (`2 vCPUs`, `1 GB RAM`). O swap de 2 GB configurado no boot evita erros de falta de memória (OOM) durante a compilação das extensões PHP da imagem Docker. |
| **Engine e classe do banco** | RDS PostgreSQL `15`, classe `db.t3.micro`, `20 GB gp2` | Garante paridade de banco de dados com o ambiente Docker local (`postgres:15`), reduz custos por usar a menor classe disponível e evita gerenciamento manual de patches e backups de banco na EC2. |
| **AMI da EC2 e build Docker** | Amazon Linux 2023 (`al2023-ami-2023*-x86_64`) com `DOCKER_BUILDKIT=0 docker build` + `docker compose up -d` | AMI oficial mantida pela AWS com suporte nativo a `docker` via `dnf`. Como o Docker Compose v5+ exige `buildx >= 0.17.0` (não incluso no pacote padrão do AL2023), a imagem é construída via `DOCKER_BUILDKIT=0 docker build` e referenciada no `docker-compose.yml` sem dependência externa de `buildx`. |
| **Extensões PHP (`pdo_pgsql` + `pgsql`)** | Instalação explícita das 9 extensões obrigatórias do Moodle + `pgsql` | O Moodle 4.1 exige `mbstring`, `curl`, `zip`, `simplexml`, `intl`, `pdo_pgsql`, `gd`, `opcache` e `sodium`, além da extensão `pgsql` (`pg_connect`) requerida pelo driver `native/pgsql`. |
| **Topologia de rede** | VPC `10.0.0.0/16` com **2 subnets públicas** + **2 subnets privadas** em `us-east-1a` e `us-east-1b` | Isola o banco de dados em subnets sem rota direta para o Internet Gateway, cumpre a exigência mínima de 2 AZs distintas do `aws_db_subnet_group` e deixa a camada pública pronta para futura evolução com Application Load Balancer multi-AZ. |
| **Acesso IAM na EC2** | `data "aws_iam_instance_profile"` referenciando `LabInstanceProfile` | O AWS Academy Learner Lab bloqueia criação de `aws_iam_role`, `aws_iam_policy`, `aws_iam_instance_profile` e `aws_iam_user`. A consulta prévia via AWS CLI confirmou `LabInstanceProfile` (vinculado à `LabRole`) na conta. |
| **Acesso HTTP sem TLS/DNS customizado** | DNS público automático da EC2 na porta `80` | Route 53 (`aws_route53_*`), ACM (`aws_acm_*`) e CloudFront (`aws_cloudfront_*`) não são permitidos no Learner Lab; o DNS público da EC2 é a alternativa oficial para o ambiente educacional. |
| **Pipeline CI/CD (`terraform-plan.yml`)** | Execução em `pull_request` com `AWS_SESSION_TOKEN`, comentário automático na PR e variáveis efêmeras mascaradas | Permite validar `init`, `validate` e `plan` automaticamente em cada PR sem expor credenciais ou exigir `terraform.tfvars` versionado, gerando valores descartáveis mascarados com `::add-mask::` exclusivamente para o plano. |

---

## Componentes

### VPC

- **Recurso:** `module.networking.aws_vpc.main` (`moodle-challenge-vpc`)
- **Configuração:** bloco CIDR `10.0.0.0/16` na região `us-east-1`, com `enable_dns_support = true` e `enable_dns_hostnames = true` habilitados para resolução interna do endpoint do RDS e geração automática do DNS público da EC2.
- **Tags padrão (`default_tags`):** `Project = "moodle-challenge"` e `ManagedBy = "Terraform"`.

### Subnets

| Nome | Tipo | CIDR | Availability Zone | `map_public_ip_on_launch` | Papel na Arquitetura |
|---|---|---|---|---|---|
| `moodle-challenge-public-subnet-1` | Pública | `10.0.1.0/24` | `us-east-1a` | `true` | Hospeda a instância EC2 com Docker + Moodle |
| `moodle-challenge-public-subnet-2` | Pública | `10.0.2.0/24` | `us-east-1b` | `true` | Segunda AZ pública exigida para redundância/expansão futura (ex.: ALB) |
| `moodle-challenge-private-subnet-1` | Privada | `10.0.11.0/24` | `us-east-1a` | `false` | Sub-rede privada AZ-A do `aws_db_subnet_group` do RDS |
| `moodle-challenge-private-subnet-2` | Privada | `10.0.12.0/24` | `us-east-1b` | `false` | Sub-rede privada AZ-B obrigatória para o `aws_db_subnet_group` |

### Internet Gateway e Route Table

- **Internet Gateway:** `module.networking.aws_internet_gateway.main` (`moodle-challenge-igw`), anexado à VPC para permitir tráfego de entrada e saída nas subnets públicas.
- **Route Table Pública:** `module.networking.aws_route_table.public` (`moodle-challenge-public-rt`), contendo rota padrão `0.0.0.0/0 → moodle-challenge-igw`, associada explicitamente às duas subnets públicas (`aws_route_table_association.public[0..1]`). As subnets privadas não possuem rota para o IGW.

### Security Group — EC2

- **Recurso:** `module.networking.aws_security_group.app` (`moodle-challenge-sg-app`)
- **Regras de Ingress:**
  - `TCP 80` de `0.0.0.0/0` — acesso HTTP público à aplicação Moodle.
  - `TCP 22` de `var.ssh_allowed_cidr` — acesso administrativo SSH restrito ao IP público do administrador (`/32`) via `terraform.tfvars` local.
- **Regras de Egress:**
  - `All traffic (-1)` para `0.0.0.0/0` — necessário para download de pacotes (`dnf`), imagem Docker, código do Moodle e comunicação privada com o RDS na porta `5432`.

### Security Group — RDS

- **Recurso:** `module.networking.aws_security_group.db` (`moodle-challenge-sg-db`)
- **Regras de Ingress:**
  - `TCP 5432` com origem **restrita exclusivamente ao Security Group `moodle-challenge-sg-app`** (`security_groups = [aws_security_group.app.id]`), bloqueando qualquer acesso direto da Internet ou de outros recursos fora da camada de aplicação.
- **Regras de Egress:** padrão da VPC (`All traffic`).

### Instância EC2

- **Recursos:** `module.compute.aws_instance.moodle` (`moodle-challenge-ec2-moodle`) e `module.compute.aws_key_pair.main` (`moodle-challenge-key`).
- **Configuração:**
  - AMI dinâmica via `data "aws_ami" "amazon_linux_2023"` (`al2023-ami-2023*-x86_64`, `most_recent = true`).
  - Tipo `t3.micro` na `public_subnet_id`, com `associate_public_ip_address = true`, volume raiz EBS `20 GB gp3` com `encrypted = true` e `iam_instance_profile = LabInstanceProfile` (via `data "aws_iam_instance_profile"`).
  - `user_data.sh` injetado por `templatefile()` recebendo os outputs do módulo `database` (`db_host`, `db_port`, `db_name`, `db_username`, `db_password`): cria swap de 2 GB, instala Docker Engine e Docker Compose v2, gera `/opt/moodle/{Dockerfile,docker-compose.yml,.env}` (`.env` com permissão `600`), constrói a imagem Moodle 4.1 e sobe o serviço na porta `80`.
- **Outputs:** `public_ip`, `public_dns` (`ec2_public_dns`) e `ec2_instance_id`.

### RDS PostgreSQL

- **Recursos:** `module.database.aws_db_subnet_group.main` (`moodle-challenge-db-subnet-group`) e `module.database.aws_db_instance.main` (`moodle-challenge-db`).
- **Configuração:**
  - Engine `postgres` versão `15`, classe `db.t3.micro`, armazenamento `20 GB gp2`, `multi_az = false`, `publicly_accessible = false`, `backup_retention_period = 0`, `skip_final_snapshot = true`, `deletion_protection = false`.
  - Associado ao Security Group `moodle-challenge-sg-db` e às duas subnets privadas (`us-east-1a` e `us-east-1b`).
- **Outputs:** `rds_endpoint` (`host:5432`), `db_host` (`address`), `rds_port` (`5432`), `db_name`, além de `db_username` e `db_password` marcados como `sensitive = true` apenas para consumo interno do módulo `compute` (não expostos nos outputs raiz).

---

## Segurança

A solução aplica **defesa em profundidade** em todas as camadas:

1. **Isolamento de rede do banco de dados:** o RDS PostgreSQL está em **subnets privadas** sem rota para o Internet Gateway e com `publicly_accessible = false` (não recebe IP público). Mesmo conhecendo o hostname, nenhuma origem externa consegue alcançá-lo.
2. **Menor privilégio em Security Groups:** o `moodle-challenge-sg-db` libera a porta `5432` **somente** para instâncias vinculadas ao `moodle-challenge-sg-app` (nunca `0.0.0.0/0`). O acesso SSH (`22`) no `sg-app` é parametrizado via `var.ssh_allowed_cidr` (com aviso explícito de segurança na variável) e restringido ao IP público `/32` do operador no `terraform.tfvars` local.
3. **Proteção de credenciais e estado:**
   - Variáveis sensíveis (`db_username`, `db_password`, `ec2_public_key`) possuem `sensitive = true` e **não** definem `default`, impedindo exibição em texto claro no `terraform plan`/`apply` (`user_data = (sensitive value)`).
   - No ambiente Docker local, todas as credenciais do `docker-compose.yml` usam interpolação `${VAR_NAME}` carregadas de `docker/.env` (override opcional sobre `.env.example`).
   - O `.gitignore` bloqueia `.env`, `.terraform/`, `*.tfvars`, `terraform.tfstate`, `terraform.tfstate.backup`, `*.pem`, `*.key`, `id_rsa` e `.venv/`. A chave privada `labsuser.pem` permanece fora do repositório (`~/.ssh/labsuser.pem`).
   - Na EC2, `/opt/moodle/.env` é criado com permissão restrita `chmod 600` e o volume EBS raiz utiliza criptografia em repouso (`encrypted = true`).
4. **IAM mínimo no Learner Lab:** nenhum recurso `aws_iam_role`, `aws_iam_policy`, `aws_iam_instance_profile` ou `aws_iam_user` é criado; a EC2 reutiliza o `LabInstanceProfile` existente via `data source`.
5. **CI/CD seguro:** o workflow `terraform-plan.yml` usa credenciais STS temporárias via GitHub Secrets (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`), aplica `::add-mask::` nas variáveis efêmeras e passa a saída do plano via `env:` para evitar injeção de script.

---

## Escalabilidade

### Limitações Atuais (Escopo AWS Academy Learner Lab)

- **Ponto único de falha na camada de aplicação:** instância EC2 única (`t3.micro`, single-AZ) com armazenamento local (`moodle_data` / `moodle_www` em volumes Docker no EBS).
- **Banco de dados Single-AZ:** RDS `db.t3.micro` sem failover automático (`multi_az = false`) e sem réplicas de leitura.
- **Sem HTTPS nativo / CDN:** restrições do Learner Lab impedem ACM, Route 53 e CloudFront; o tráfego chega direto em HTTP porta `80`.
- **Build em tempo de boot:** o `user_data.sh` compila a imagem Docker na EC2 (~4–5 min), o que aumentaria o tempo de escala horizontal.

### Evolução para Produção Real (Mudanças no Terraform)

1. **Camada Web elástica e HTTPS:** adicionar `aws_lb` (Application Load Balancer) nas **duas subnets públicas** já criadas com certificado TLS via `aws_acm_certificate` + `aws_route53_record`, movendo as EC2 para subnets privadas gerenciadas por `aws_launch_template` + `aws_autoscaling_group` com políticas de escala por CPU/requisições.
2. **Imagem pré-construída:** publicar a imagem Docker do Moodle no **Amazon ECR** via GitHub Actions para reduzir o tempo de boot de minutos para segundos.
3. **Sessões e arquivos compartilhados (`moodledata`):** provisionar **Amazon EFS** (montado em todas as instâncias do ASG para `/var/moodledata`) e **Amazon ElastiCache (Redis)** para cache e sessões distribuídas do Moodle.
4. **Alta disponibilidade de dados:** ativar `multi_az = true`, `storage_encrypted = true`, `backup_retention_period = 7` e `deletion_protection = true` no módulo `database`, além de migrar o estado Terraform para backend remoto **S3 + DynamoDB** (conforme `terraform/backend.tf.example`).

---

## Custo Estimado

Estimativa mensal de operação contínua (**730 horas/mês**, modelo **On-Demand**) na região **`us-east-1` (N. Virginia)**, considerando a configuração real provisionada pelos módulos Terraform:

| Serviço | Tipo / Configuração | Cálculo Base (`us-east-1`) | Custo Estimado (USD/mês) |
|---|---|---|---:|
| **Amazon EC2** | `t3.micro`, Linux, On-Demand, 730h | `$0.0104/h × 730h` | **\$7.59** |
| **Amazon RDS (PostgreSQL 15)** | `db.t3.micro`, Single-AZ, 730h + 20 GB `gp2` | `($0.018/h × 730h) + (20 × $0.115)` | **\$15.44** |
| **Armazenamento EBS (EC2)** | `20 GB gp3` (criptografado) | `20 GB × $0.08/GB` | **\$1.60** |
| **VPC / Subnets / IGW / SGs** | VPC, 4 subnets, IGW, Route Table, 2 SGs | Sem custo fixo adicional (sem NAT Gateway) | **\$0.00** |
| **Transferência de dados (saída)** | Estimativa educacional de `10 GB/mês` para Internet | `$0.09/GB × 10 GB` *(coberto pelo Free Tier de 100 GB quando aplicável)* | **\$0.90** |
| **Total estimado** | **Uso contínuo 24×7 (730h/mês)** | | **\$25.53/mês** |

> **Observação sobre o AWS Academy Learner Lab:** como os recursos são provisionados sob demanda apenas durante testes/validação e destruídos ao final de cada sessão via `terraform destroy`, o consumo real no crédito do Lab fica abaixo de **\$0.10 por sessão de 2 horas**.
>
> **Referência:** [AWS Pricing Calculator (`us-east-1`)](https://calculator.aws/) — valores On-Demand de referência para `t3.micro`, `db.t3.micro` (PostgreSQL Single-AZ, 20 GB `gp2`) e EBS `20 GB gp3`.
