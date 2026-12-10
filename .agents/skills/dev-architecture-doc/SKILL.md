---
name: dev-architecture-doc
description: >-
  Use this skill when creating, filling, or reviewing docs/architecture-design.md
  from docs/architecture-design-template.md, including architecture diagrams,
  design justifications, component tables, and AWS cost estimates.
---

# Elaboração do Documento de Arquitetura (`docs/architecture-design.md`)

Procedimento para produzir a entrega obrigatória eliminatória `docs/architecture-design.md` com total fidelidade ao código Terraform implementado e à rubrica de avaliação.

## Pré-leitura Obrigatória

1. Leia `.agents/specs/architecture-doc-spec.md`.
2. Inspecione os arquivos reais em `terraform/` (se já implementados) para extrair CIDRs, tipos de instância, regras de Security Group, configurações do RDS e conteúdo do `user_data.sh`.
3. Use `docs/architecture.md` apenas como referência conceitual — não copie trechos genéricos sem refletir o código real.

## Passos de Execução

1. **Criar a partir do template (preservando o original):**
   - Copie `docs/architecture-design-template.md` para `docs/architecture-design.md`. Nunca apague ou sobrescreva o template.
2. **Preservar exatamente os 7 títulos H2:**
   - `## Visão Geral`
   - `## Diagrama de Arquitetura`
   - `## Decisões de Design`
   - `## Componentes`
   - `## Segurança`
   - `## Escalabilidade`
   - `## Custo Estimado`
3. **Preencher o Diagrama de Arquitetura:**
   - Inclua diagrama completo cobrindo: VPC + CIDR, 1 subnet pública + 2 subnets privadas em AZs distintas (`us-east-1a` e `us-east-1b`), Internet Gateway, Route Table pública (`0.0.0.0/0 → IGW`), EC2 (`t3.medium`, Docker + Moodle), RDS PostgreSQL 15 (`db.t3.micro`, `publicly_accessible = false`), Security Group da EC2 (`80`, `22`), Security Group do RDS (`5432 ← SG EC2`), `LabRole` (data source) e fluxo `Internet → IGW → EC2 → RDS`.
4. **Preencher todas as seções técnicas e custos:**
   - Em **Decisões de Design**, justifique o *porquê* de cada escolha (incluindo restrições do Learn Lab).
   - Em **Componentes**, documente parâmetros reais do Terraform.
   - Em **Segurança** e **Escalabilidade**, cubra defesa em profundidade e caminho de evolução para produção.
   - Em **Custo Estimado**, preencha a tabela `us-east-1` (730h/mês), some o total corretamente e inclua o link compartilhável gerado na AWS Pricing Calculator.
5. **Remover todos os marcadores pendentes:**
   - Garanta **zero** ocorrências de `<!-- TODO:` em `docs/architecture-design.md`.

## Validação Obrigatória

1. Confirme que `docs/architecture-design.md` existe e `docs/architecture-design-template.md` permanece intacto.
2. Busque por `TODO` em `docs/architecture-design.md` e confirme resultado vazio.
3. Confirme que os 7 títulos H2 obrigatórios estão presentes e com grafia idêntica.
4. Execute `pytest tests/test_docs_exist.py tests/test_architecture_template_sections.py -v` (se `pytest` estiver disponível).
