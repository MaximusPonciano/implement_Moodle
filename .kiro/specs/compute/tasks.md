# Implementation Plan (Tasks) — Módulo Terraform `compute`

- [x] 1. Definir interface de variáveis do módulo `compute`
  - Declarar `project_name`, `public_subnet_id`, `sg_app_id`, `ec2_instance_type` (default `t3.micro`), `iam_instance_profile_name` (default `LabInstanceProfile`) e parâmetros de conexão RDS em `terraform/modules/compute/variables.tf`.
  - Marcar `ec2_public_key`, `db_username` e `db_password` com `sensitive = true` e sem `default`.
  - _Requirements: 1.3, 2.1, 3.2_

- [x] 2. Implementar data sources e recursos principais em `terraform/modules/compute/main.tf`
  - Configurar `data "aws_ami" "amazon_linux_2023"` (`al2023-ami-2023*-x86_64`, `most_recent = true`).
  - Configurar `data "aws_iam_instance_profile" "lab"` referenciando `LabInstanceProfile` (sem criar recursos IAM).
  - Declarar `aws_key_pair.main` e `aws_instance.moodle` com EBS `20 GB gp3` criptografado e `user_data = templatefile(...)`.
  - _Requirements: 1.1, 1.2, 1.3, 2.1, 2.2, 3.1, 4.1_

- [x] 3. Implementar script de inicialização `terraform/modules/compute/user_data.sh`
  - Configurar `#!/bin/bash`, `set -euo pipefail`, log em `/var/log/user-data.log` e swap de 2 GB para `t3.micro`.
  - Instalar Docker Engine + Docker Compose v2 plugin e preparar `/opt/moodle/{Dockerfile,docker-compose.yml,.env}` (`chmod 600`) com extensões PHP obrigatórias + `pgsql`.
  - Corrigir build no Amazon Linux 2023 usando `DOCKER_BUILDKIT=0 docker build -t moodle-app:latest /opt/moodle` seguido de `docker compose up -d` (sem dependência de `buildx`).
  - _Requirements: 4.1, 4.2, 4.3, 4.4_

- [x] 4. Exportar outputs do módulo e integrar na raiz `terraform/`
  - Exportar `public_ip`, `public_dns` e `ec2_instance_id` em `terraform/modules/compute/outputs.tf`.
  - Instanciar `module "compute"` em `terraform/main.tf` conectando `module.networking` e `module.database`, e exportar `ec2_public_dns`, `ec2_public_ip` e `ec2_instance_id` em `terraform/outputs.tf`.
  - _Requirements: 5.1_

- [x] 5. Validar estaticamente, em plano real e em deploy E2E na AWS
  - Executar `terraform fmt -check -recursive`, `terraform validate`, `terraform plan` (`15 to add`) e `pytest tests/ -v` (`64 passed, 0 skipped`).
  - Executar `terraform apply` no AWS Academy Learner Lab, confirmar `RDS_PORT_5432_OK` e `scripts/health-check.sh` (`exit 0`), e finalizar com `terraform destroy` (`15 destroyed`).
  - _Requirements: 2.3, 3.3, 5.2_

- [x] 6. Auditar módulo `compute` via Kiro Workflow e registrar evidência final
  - Executado workflow oficial `investigate` (`investigate-compute-module-audit`, 4m 7s) no **Kiro IDE** validando 100% dos critérios de aceitação da Spec (`PASS` em todos os requisitos e restrições do AWS Academy Learner Lab).
  - Evidência salva em `screenshots/kiro-workflow.jpg` para linkar no `entrega.md`.
  - _Requirements: Entregável 5 (Prova P2)_
