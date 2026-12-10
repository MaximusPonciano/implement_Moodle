# Design Document — Módulo Terraform `compute`

## Visão Geral do Design

O módulo `terraform/modules/compute/` encapsula a camada de aplicação do Moodle na AWS. Ele consome outputs de rede (`public_subnet_id`, `sg_app_id`) do módulo `networking` e outputs de conexão (`db_host`, `rds_port`, `db_name`, `db_username`, `db_password`) do módulo `database`, entregando uma instância EC2 pronta com Moodle 4.1 rodando em Docker na porta `80`.

---

## Arquitetura do Módulo

```mermaid
flowchart LR
    NET["module.networking<br/>public_subnet_id<br/>sg_app_id"] --> EC2["aws_instance.moodle<br/>t3.micro · AL2023<br/>EBS 20 GB gp3 (encrypted)"]
    DB["module.database<br/>db_host, rds_port, db_name<br/>db_username, db_password"] -->|"templatefile()"| UD["user_data.sh<br/>Swap 2 GB + Docker + Compose v2<br/>Moodle 4.1 (:80)"]
    UD --> EC2
    AMI["data.aws_ami<br/>amazon_linux_2023"] --> EC2
    LAB["data.aws_iam_instance_profile<br/>LabInstanceProfile"] --> EC2
    KEY["aws_key_pair.main<br/>var.ec2_public_key"] --> EC2
    EC2 --> OUT["Outputs<br/>public_ip · public_dns · ec2_instance_id"]
```

---

## Estrutura de Arquivos

| Arquivo | Responsabilidade |
|---|---|
| `terraform/modules/compute/main.tf` | Data sources (`aws_ami`, `aws_iam_instance_profile`), `aws_key_pair` e `aws_instance` com `templatefile()` e `root_block_device` criptografado |
| `terraform/modules/compute/variables.tf` | Declaração tipada e documentada de todas as entradas, com `sensitive = true` sem `default` em `ec2_public_key`, `db_username` e `db_password` |
| `terraform/modules/compute/outputs.tf` | Exportação de `public_ip`, `public_dns` e `ec2_instance_id` |
| `terraform/modules/compute/user_data.sh` | Script Bash idempotente de bootstrap da EC2 (swap 2 GB, Docker, Compose v2, build da imagem Moodle 4.1 com `pgsql` e subida na porta `80`) |

---

## Decisões Técnicas Principais

1. **`LabInstanceProfile` via Data Source:** validado previamente na conta AWS Academy (`556868118808`) via `aws iam get-instance-profile`; `LabRole` como instance profile retorna `NoSuchEntity`, enquanto `LabInstanceProfile` existe e está vinculado à role `LabRole`.
2. **Swap de 2 GB no Boot (`t3.micro`):** compilar extensões PHP (`gd`, `intl`, `mbstring`, `sodium`, `pgsql`) consome picos acima de 1 GB de RAM; o swap de 2 GB garante estabilidade no build sem precisar subir o custo da instância.
3. **Build sem Dependência de `buildx` no Amazon Linux 2023:** o plugin Docker Compose v5+ exige `buildx >= 0.17.0` ao rodar `docker compose up -d --build`, que não vem empacotado no `docker` do AL2023. A imagem é construída com `DOCKER_BUILDKIT=0 docker build -t moodle-app:latest /opt/moodle` e referenciada como `image: moodle-app:latest` no `docker-compose.yml`.
4. **Isolamento de Credenciais no `.env` da EC2:** `/opt/moodle/.env` recebe as variáveis do RDS via `templatefile()` e aplica `chmod 600`, impedindo leitura por usuários não privilegiados.
5. **Reconstrução Determinística:** `user_data_replace_on_change = true` garante que alterações no script de bootstrap recriem a instância de forma previsível.

---

## Estratégia de Validação

- **Estática:** `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate` e `pytest tests/ -v` (`test_terraform_module_structure.py` + `test_todo_comments.py`).
- **Plano real:** `terraform plan` confirmando resolução de `data.aws_ami` e `data.aws_iam_instance_profile`, `user_data = (sensitive value)` e zero recursos IAM criados.
- **End-to-End na AWS:** `terraform apply`, validação TCP `EC2 → RDS:5432`, `scripts/health-check.sh http://<ec2_public_dns>` (`exit 0`) e limpeza completa com `terraform destroy`.
