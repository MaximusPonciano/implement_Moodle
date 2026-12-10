# Especificação do Documento de Arquitetura (`docs/architecture-design.md`)

Fontes oficiais: `devops_20262/provas/prova-segundo-bimestre-pratica.md`, `docs/architecture-design-template.md`, `docs/architecture.md` e `tests/test_architecture_template_sections.py`.

---

## 1. Regra Eliminatória

- O arquivo **`docs/architecture-design.md` é entrega obrigatória e eliminatória (`15%` na Prova P2)** — sua ausência **zera a nota desta parte da prova**.
- Deve ser criado como cópia de `docs/architecture-design-template.md` (sem apagar nem alterar o template).
- Todos os blocos `<!-- TODO: ... -->` do `docs/architecture-design.md` devem ser removidos e substituídos por conteúdo técnico real.

---

## 2. Títulos H2 Obrigatórios (Ordem e Grafia Exatas)

1. `## Visão Geral`
2. `## Diagrama de Arquitetura`
3. `## Decisões de Design`
4. `## Componentes`
5. `## Segurança`
6. `## Escalabilidade`
7. `## Custo Estimado`

---

## 3. Critérios de Qualidade por Seção

### `## Visão Geral`
- 2 a 4 parágrafos explicando o objetivo da infraestrutura, os serviços AWS (`VPC`, `EC2`, `RDS`), como o Moodle roda em Docker na EC2 conectando ao RDS PostgreSQL 15 privado e as restrições do AWS Academy Learner Lab.

### `## Diagrama de Arquitetura`
- Diagrama atualizado (ASCII, Mermaid ou imagem própria em `docs/img/`) refletindo a implementação real no Terraform:
  - VPC com CIDR real (ex.: `10.0.0.0/16`) em `us-east-1`
  - **2 subnets públicas** (AZ-A e AZ-B, com EC2 na pública) e **2 subnets privadas** (AZ-A e AZ-B, DB Subnet Group do RDS)
  - Internet Gateway e Route Table pública (`0.0.0.0/0 → IGW`)
  - Instância EC2 (`t3.micro` ou tipo configurado, Docker + Moodle)
  - Instância RDS PostgreSQL 15 (`db.t3.micro`, `publicly_accessible = false`)
  - Security Group `sg-app` (HTTP `80`, SSH `22` restrito) e Security Group `sg-db` (`5432 ← sg-app`)
  - Fluxo completo: `Internet → IGW → EC2 → RDS` e referência ao profile do Lab (`LabInstanceProfile` / `LabRole`)

### `## Decisões de Design`
- Tabela com justificativas técnicas reais (*por quê*) para cada escolha: tipo da EC2, RDS PostgreSQL 15 `db.t3.micro`, AMI (AL2023/Ubuntu), topologia 2 públicas + 2 privadas em 2 AZs, profile existente do Lab sem criar IAM roles, HTTP na porta 80 sem ACM/Route53/CloudFront.

### `## Componentes`
- Subseções preenchidas com identificadores, tipos, CIDRs, portas e parâmetros reais do Terraform (`VPC`, `Subnets`, `Internet Gateway e Route Table`, `Security Group — EC2`, `Security Group — RDS`, `Instância EC2`, `RDS PostgreSQL`).

### `## Segurança`
- Justificar: por que o RDS está em subnet privada (`publicly_accessible = false`), como `sg-db` e `sg-app` aplicam menor privilégio, proteção de credenciais (`sensitive = true` sem `default`, `.gitignore`), restrição de SSH e uso do profile pré-existente do Lab.

### `## Escalabilidade`
- Limitações do Learner Lab e evolução para produção real (ALB + ACM HTTPS, Auto Scaling Group multi-AZ, RDS Multi-AZ, EFS para `moodledata`, ElastiCache Redis).

### `## Custo Estimado`
- Estimativa mensal na região `us-east-1` (730h/mês) para EC2 + RDS + EBS + transferência de dados usando a [AWS Pricing Calculator](https://calculator.aws/) (com link compartilhável) ou valores conhecidos do Learner Lab.
