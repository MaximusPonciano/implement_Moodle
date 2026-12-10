# Proibições, Segurança e Proteção do Template (Prova P2)

Estas regras listam **o que é estritamente proibido fazer**, cobrindo restrições do **AWS Academy Learner Lab**, **segurança**, **integridade do template** e **regras bloqueantes da entrega da Prova P2**.

---

## 1. Proibições do AWS Academy Learner Lab (Hard Stops)

- **NUNCA declare blocos `resource` para IAM:**
  - Proibido: `aws_iam_role`, `aws_iam_role_policy`, `aws_iam_policy`, `aws_iam_instance_profile`, `aws_iam_user`, `aws_iam_group`.
  - Obrigatório: utilizar o instance profile pré-existente no Learner Lab (`LabInstanceProfile` ou `LabRole` via `data "aws_iam_instance_profile"` — valide qual existe na sua conta antes do `apply`).
- **NUNCA declare recursos bloqueados no Learner Lab:**
  - Proibido: `aws_route53_*`, `aws_acm_*`, `aws_cloudfront_*`.
  - Alternativa obrigatória: usar o DNS público/IP automático da EC2 e HTTP na porta `80`.
- **NUNCA provisione recursos fora de `us-east-1`**, salvo orientação expressa do professor.

---

## 2. Proibições de Segurança de Rede e Banco de Dados

- **NUNCA** configure a instância RDS com `publicly_accessible = true` (sempre `false`).
- **NUNCA** libere a porta `5432` (PostgreSQL) no Security Group `sg-db` para `0.0.0.0/0` ou qualquer bloco CIDR externo. A entrada da porta `5432` DEVE aceitar **somente** o Security Group `sg-app` da EC2.
- **NUNCA** deixe a porta `22` (SSH) hardcoded para `0.0.0.0/0` no módulo `networking`. Utilize `var.ssh_allowed_cidr` restrito ao seu IP (`/32`) em uso real e mantenha aviso explícito de segurança.
- **NUNCA** crie `networking` ou `aws_db_subnet_group` com menos de **2 Availability Zones distintas** (ex.: `us-east-1a` e `us-east-1b`).

---

## 3. Proibições de Credenciais, Secrets e Git

- **NUNCA** escreva senhas, chaves privadas, tokens STS ou chaves AWS em texto literal em arquivos versionados (`.tf`, `.yml`, `.sh`, `.md`, `*.example`, `.kiro/specs/`).
- **NUNCA** defina valor `default` para variáveis sensíveis (`db_username`, `db_password`, `ec2_public_key`).
- **NUNCA** versione ou force com `git add -f` arquivos sensíveis ou de estado:
  - `.env`, `.env.*` (exceto `.env.example`)
  - `.terraform/`
  - `*.tfvars` (exceto `*.tfvars.example`)
  - `terraform.tfstate` e `terraform.tfstate.backup`
  - `*.pem`, `*.key`, `id_rsa`, `~/.aws/credentials`
- **NUNCA** remova nenhum dos 7 padrões obrigatórios de segurança do `.gitignore` (`*.tfvars`, `terraform.tfstate`, `terraform.tfstate.backup`, `.env`, `*.pem`, `*.key`, `id_rsa`).
  - *Exceção permitida para a Prova P2:* adicionar `.terraform/` ao `.gitignore` e liberar `!.kiro/specs/` para versionar a **Kiro Spec** obrigatória no fork (mantendo o restante de `.kiro/` ignorado e sem secrets).

### Protocolo de Incidente (Exposição Acidental de Credenciais)

Se qualquer padrão `AKIA[0-9A-Z]{16}` ou `ASIA[0-9A-Z]{16}` vazar em commit:
1. **Revogue imediatamente** no portal AWS Academy (botão **End Lab** encerra a sessão e invalida tokens).
2. **Reporte ao professor por e-mail**, informando o dado exposto e o commit.
3. **Remova do histórico** apenas após autorização (`git rebase` / `git filter-branch`) e inicie nova sessão do Learner Lab.

---

## 4. Arquivos Protegidos do Template (Não Tocar)

- **NUNCA altere ou delete os testes em `tests/`** (`9` testes de propriedade + `conftest.py`).
  - *Nota técnica:* `tests/test_todo_comments.py` valida o template verificando `# TODO:` em `.yml/.yaml/.tf/.sh/.env.example` dentro de `docker/` e `terraform/` (exceto `terraform/versions.tf`). **Não altere o teste**; veja `.agents/specs/cicd-and-testing-spec.md` para como manter `cd tests && pytest -v` passando sem deixar stubs pendentes.
- **NUNCA apague ou renomeie** os 7 guias obrigatórios em `docs/`.
- **NUNCA edite `docs/architecture-design-template.md`** como entrega final — crie e preencha a cópia `docs/architecture-design.md`.
- **NUNCA quebre os contratos** de `scripts/health-check.sh` (`set -euo pipefail`, `${1:-http://localhost:8080}`) e `docker/Dockerfile` (`FROM php:8.1-apache` e 9 extensões PHP obrigatórias).

---

## 5. Proibições de Entrega (Prova P2) e Operação AWS

- **NUNCA** entregue sem `docs/architecture-design.md` completo (zero `<!-- TODO: -->`) — critério eliminatório que zera a nota prática.
- **NUNCA** inclua screenshots, código Terraform, Specs ou quaisquer arquivos extras dentro de `entregas/provaSegundoBi/SEU-RA/` no repositório da disciplina (`devops_20262`) — lá deve existir **somente `entrega.md`** com links para o fork de `implement_Moodle` (PRs com arquivos extras são bloqueados automaticamente).
- **NUNCA** copie solução de colegas; **NUNCA** deixe recursos ativos após validar na AWS (`terraform destroy` obrigatório ao fim da sessão); **NUNCA** inicie `terraform apply` com sessão STS próxima de expirar (> 3h).
