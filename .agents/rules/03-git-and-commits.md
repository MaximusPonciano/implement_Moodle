# Padrões de Git, Commits e Entrega (Prova P2)

Este projeto adota **Conventional Commits** (commits semânticos, exigidos no Entregável 6 da Prova P2), branches focadas e um fluxo específico de entrega em dois repositórios.

---

## 1. Formato de Commit (Conventional Commits)

```text
<tipo>(<escopo>): <descrição curta no imperativo>

[corpo opcional explicando o porquê da mudança e impactos]
```

### Regras da Mensagem

- **Assunto:** máximo 72 caracteres, minúsculas após o prefixo, verbo no imperativo e **sem ponto final**.
- **Tipos permitidos:**
  - `feat`: nova funcionalidade, módulo Terraform, `user_data.sh`, `docs/architecture-design.md`, Kiro Spec ou entrega `entrega.md`.
  - `fix`: correção de bug, permissão, sintaxe, health check ou erro de pipeline.
  - `docs`: documentação (`README.md`, `docs/architecture-design.md`, evidências).
  - `ci`: criação ou ajuste em workflows do GitHub Actions (`.github/workflows/`).
  - `refactor`: reorganização de código sem alterar comportamento.
  - `test`: validações relacionadas à suíte (sem alterar `tests/` protegido).
  - `security`: endurecimento de Security Groups, `.gitignore`, variáveis sensíveis.
  - `chore`: manutenção geral e customizações `.agents/`.
- **Escopos recomendados:**
  - `terraform`, `networking`, `compute`, `database`, `user-data`
  - `docker`, `ci`, `docs`, `arch`, `scripts`, `kiro`, `agents`, `prova2`

### Exemplos Válidos

- `feat(networking): criar vpc com duas azs, subnets e security groups sg-app e sg-db`
- `feat(database): provisionar rds postgresql 15 privado com outputs para compute`
- `feat(compute): configurar ec2 t3.micro com user_data e profile do lab`
- `ci(terraform): implementar workflow terraform-plan com comentario em pr`
- `docs(arch): preencher architecture-design com diagrama e custos`
- `feat(kiro): adicionar spec do modulo networking em .kiro/specs`
- `feat(prova2): entrega - NOME COMPLETO (RA: SEU-RA)` *(no repo `devops_20262`)*

---

## 2. Fluxo em Dois Repositórios (Prova P2)

1. **Fork do projeto (`implement_Moodle`):**
   - Trabalhe em branch dedicada (ex.: `feature/terraform-aws`) a partir de `main` e faça commits atômicos por camada.
   - Abra PR no seu fork para validar a execução do workflow `terraform-plan.yml` com comentário automático na PR (e salve o screenshot na aba **Actions**).
   - Versione todas as evidências no fork (`screenshots/` ou `docs/img/`, `.kiro/specs/<modulo>/`, `docs/architecture-design.md`).
2. **Fork da disciplina (`devops_20262`):**
   - Crie a branch `prova2/SEU-RA`.
   - Adicione **apenas** `entregas/provaSegundoBi/SEU-RA/entrega.md` (somente links para o fork do projeto).
   - Commit obrigatório: `feat(prova2): entrega - SEU NOME (RA: SEU-RA)`.
   - Título obrigatório do PR: `[Prova P2] RA: SEU-RA - SEU NOME`.

---

## 3. Regra de Code Review e Checklist Pré-Commit Obrigatório

> **REGRA BLOQUEANTE:** **NUNCA** execute `git commit` automaticamente após implementar ou alterar código. Sempre finalize as validações técnicas, apresente os arquivos/resumo das mudanças para o **code review do usuário** e execute os **micro-commits atômicos** somente após autorização explícita.

Antes de executar `git commit` (após aprovação do usuário):

1. **Arquivos rastreados e ignorados:**
   - Execute `git status` e `git diff --cached`.
   - Confirme ausência de `.env`, `.terraform/`, `*.tfvars`, `terraform.tfstate*`, `*.pem`, `*.key` e `id_rsa`.
   - Nunca use `git add -f` em arquivos ignorados.
2. **Varredura de secrets:**
   - Confirme ausência de `AKIA[0-9A-Z]{16}`, `ASIA[0-9A-Z]{16}`, `PRIVATE KEY` ou senhas literais no diff.
3. **Validações técnicas por escopo alterado:**
   - `terraform/`: `terraform fmt -check -recursive`, `terraform init -backend=false` e `terraform validate`.
   - `docker/`: `docker compose -f docker/docker-compose.yml config --quiet`.
   - `.github/workflows/`: checagem YAML + `name:` e comentário em todo step `run:`.
   - `docs/architecture-design.md`: zero `<!-- TODO: -->` e 7 títulos H2 preservados.
   - Suíte completa: `cd tests && pytest -v` passando.
4. **Integridade do template:**
   - Confirme que nenhum arquivo protegido de `tests/` ou guia base de `docs/` foi modificado.
