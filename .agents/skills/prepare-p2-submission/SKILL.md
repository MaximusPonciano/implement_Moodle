---
name: prepare-p2-submission
description: >-
  Use this skill when preparing, validating, and assembling the final Prova P2
  submission across the implement_Moodle fork and the devops_20262 discipline
  repository (entregas/provaSegundoBi/SEU-RA/entrega.md).
---

# Preparação da Entrega Final — Prova P2 (`prepare-p2-submission`)

Guia passo a passo para fechar todos os 6 entregáveis no fork `implement_Moodle` e registrar corretamente apenas o `entrega.md` no repositório `devops_20262`.

## 1. Checklist no Fork `implement_Moodle`

Confirme cada item antes de gerar o `entrega.md`:

1. **Entregável 1 (Docker Local — `15%`):**
   - `docker compose -f docker/docker-compose.yml config --quiet` válido e `docker/.env` fora do Git.
   - Screenshot do Moodle em `http://localhost:8080` + status dos containers salvo em `screenshots/` (ou `docs/img/`).
2. **Entregável 2 (Terraform — `30%`):**
   - Módulos `networking` (≥ 2 subnets públicas + ≥ 2 privadas, `sg-app`, `sg-db`), `compute` (`t3.micro`, `LabInstanceProfile`/`LabRole`, `user_data.sh`, `public_ip`/`public_dns`) e `database` (RDS privado + outputs de conexão) implementados.
   - Screenshots de `terraform fmt -check -recursive`, `terraform validate` e `terraform plan` salvos no fork.
3. **Entregável 3 (Arquitetura — `15%` Eliminatório):**
   - `docs/architecture-design.md` criado, 7 H2 obrigatórios intactos, zero `<!-- TODO: -->`, diagrama, justificativas e estimativa de custo preenchidos.
4. **Entregável 4 (CI/CD — `15%`):**
   - `.github/workflows/terraform-plan.yml` rodando em `pull_request` no seu fork (com `AWS_SESSION_TOKEN` e comentário na PR) + screenshot da aba **Actions**.
5. **Entregável 5 (Kiro e Kiro Workflows — `15%` — Estratégia Híbrida Antigravity + Kiro):**
   - Spec salva em `.kiro/specs/<nome-do-modulo>/` com `Requirements`, `Design` e `Tasks` (≥ 1 tarefa marcada como concluída).
   - Confirme `.gitignore` liberando `!.kiro/specs/` (mantendo o restante de `.kiro/` e `.terraform/` ignorados).
   - Screenshot do Kiro Workflow em execução/concluído salvo no fork + texto resumo de 2–5 linhas pronto para o `entrega.md` (descrevendo o que foi gerado pela IA, ajustes manuais feitos e problema resolvido).
   - **Não** exporte nem anexe histórico/transcrição de chat da IA — a prova não exige transcrição.
6. **Entregável 6 (Organização — `10%`):**
   - `README.md` atualizado (pré-requisitos, Docker local, Terraform apply, como obter URL pública do Moodle).
   - `cd tests && pytest -v` passando + screenshot salvo no fork.
   - Commits semânticos e zero credenciais expostas (`security-audit`).

## 2. Registro no Fork de `devops_20262` (Regra Bloqueante)

1. Crie a branch `prova2/SEU-RA` no seu fork de `devops_20262`.
2. Crie **apenas** o arquivo `entregas/provaSegundoBi/SEU-RA/entrega.md` seguindo o modelo oficial em `devops_20262/provas/prova-segundo-bimestre-pratica.md`, preenchendo todos os links diretos para o fork de `implement_Moodle` (URL do fork, branch, commit final, pastas de módulos, `docs/architecture-design.md`, `terraform-plan.yml`, `.kiro/specs/`, e cada screenshot), incluindo:
   - O resumo de 2–5 linhas no Entregável 5 (o que a IA gerou vs. ajustes manuais realizados);
   - A declaração de **Antigravity + Kiro** na seção `## Ferramentas de IA utilizadas` (sem anexar/exportar transcrições de chat).
3. **Validação bloqueante antes do commit/PR:**
   - Liste `entregas/provaSegundoBi/SEU-RA/` e confirme que existe **exclusivamente** `entrega.md` (nenhum screenshot, `.tf`, `.yml` ou arquivo extra — PRs com arquivos extras são bloqueados automaticamente).
4. **Commit e PR:**
   - Commit: `feat(prova2): entrega - SEU NOME (RA: SEU-RA)`
   - Título do PR: `[Prova P2] RA: SEU-RA - SEU NOME`
