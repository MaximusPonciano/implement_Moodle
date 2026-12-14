# Requirements Document — Módulo Terraform `compute`

## Introdução

Este documento especifica os requisitos do módulo Terraform `terraform/modules/compute/`, responsável por provisionar a instância Amazon EC2 que executa o Moodle 4.1+ em contêiner Docker conectado ao banco gerenciado Amazon RDS PostgreSQL 15 privado, respeitando integralmente as restrições de permissão do **AWS Academy Learner Lab** (`us-east-1`).

---

## Requisitos

### Requirement 1: Provisionamento da Instância EC2 e AMI Dinâmica

**User Story:** Como engenheiro DevOps, quero provisionar uma instância EC2 padronizada e reproduzível na subnet pública, para disponibilizar a aplicação Moodle na porta HTTP 80.

#### Acceptance Criteria

1. WHEN o módulo `compute` for aplicado, THE sistema SHALL selecionar automaticamente a AMI mais recente do **Amazon Linux 2023** (`x86_64`, `hvm`, owner `amazon`) via `data "aws_ami"`.
2. THE módulo SHALL provisionar uma `aws_instance` na subnet pública recebida de `module.networking` (`public_subnet_id`), associada exclusivamente ao Security Group `sg-app` (`sg_app_id`).
3. THE instância EC2 SHALL utilizar `t3.micro` como tipo padrão (`var.ec2_instance_type`), possuir IP público associado (`associate_public_ip_address = true`) e volume raiz EBS `20 GB gp3` com criptografia em repouso (`encrypted = true`).

---

### Requirement 2: Conformidade com Restrições do AWS Academy Learner Lab (IAM)

**User Story:** Como aluno executando o desafio no AWS Academy Learner Lab, quero reutilizar o IAM Instance Profile existente sem declarar recursos IAM, para evitar falhas de `AccessDenied` durante o `terraform apply`.

#### Acceptance Criteria

1. THE módulo SHALL referenciar o instance profile pré-existente **`LabInstanceProfile`** via `data "aws_iam_instance_profile"`.
2. THE módulo SHALL NOT declarar nenhum bloco `resource` do tipo `aws_iam_role`, `aws_iam_role_policy`, `aws_iam_policy`, `aws_iam_instance_profile` ou `aws_iam_user`.
3. THE módulo SHALL NOT utilizar recursos bloqueados no Learner Lab (`aws_route53_*`, `aws_acm_*`, `aws_cloudfront_*`), utilizando o DNS público automático da EC2 em HTTP porta `80`.

---

### Requirement 3: Gestão Segura de Chave SSH e Credenciais do Banco

**User Story:** Como engenheiro de segurança, quero que a chave SSH e as credenciais do banco RDS sejam injetadas apenas via variáveis sensíveis sem valor padrão, para impedir exposição em texto claro no código ou nos logs do Terraform.

#### Acceptance Criteria

1. THE módulo SHALL criar um recurso `aws_key_pair` utilizando `var.ec2_public_key` no formato OpenSSH (`ssh-rsa ...`).
2. THE variáveis `ec2_public_key`, `db_username` e `db_password` SHALL declarar `sensitive = true` e SHALL NOT possuir atributo `default`.
3. WHEN `terraform plan` ou `terraform apply` for executado, THE atributo `user_data` SHALL aparecer oculto como `(sensitive value)`.

---

### Requirement 4: Bootstrap Automatizado via `user_data.sh`

**User Story:** Como engenheiro DevOps, quero que a EC2 instale Docker Engine, Docker Compose v2 e suba o Moodle automaticamente no primeiro boot, para que o deploy seja 100% reproduzível sem intervenção manual via SSH.

#### Acceptance Criteria

1. THE módulo SHALL renderizar `user_data.sh` utilizando `templatefile("${path.module}/user_data.sh", { ... })` com os parâmetros de conexão do RDS (`db_host`, `db_port`, `db_name`, `db_username`, `db_password`).
2. THE script `user_data.sh` SHALL iniciar com `#!/bin/bash` e `set -euo pipefail`, registrando logs de diagnóstico em `/var/log/user-data.log`.
3. WHEN a EC2 iniciar em `t3.micro` (1 GB RAM), THE `user_data.sh` SHALL configurar swap de 2 GB antes do build da imagem Docker para prevenir falhas de memória (OOM).
4. THE `user_data.sh` SHALL instalar Docker Engine e Docker Compose v2, construir a imagem Moodle 4.1 (`php:8.1-apache` com as 9 extensões PHP obrigatórias + `pgsql`) sem dependência de `buildx`, gerar `/opt/moodle/.env` com permissão `chmod 600` apontando para o RDS privado e iniciar o contêiner na porta `80:80` via `docker compose up -d`.

---

### Requirement 5: Outputs Obrigatórios para Integração e Health Check

**User Story:** Como operador do ambiente, quero obter o IP público, o DNS público e o ID da instância nos outputs do módulo, para executar validações automatizadas com `scripts/health-check.sh`.

#### Acceptance Criteria

1. THE módulo `compute` SHALL exportar os outputs `public_ip`, `public_dns` e `ec2_instance_id`, todos com `description` explícita.
2. WHEN o bootstrap finalizar, THE endpoint `http://<public_dns>` SHALL retornar `exit 0` no script `scripts/health-check.sh`.
