---
name: dev-docker-moodle
description: >-
  Use this skill when modifying, troubleshooting, or validating the local Docker
  stack (docker/Dockerfile, docker/docker-compose.yml, docker/.env.example) or
  testing the local Moodle instance with scripts/health-check.sh.
---

# Desenvolvimento e Validação do Stack Docker Local

Procedimento para manter, customizar e validar o ambiente Docker local de referência (`Moodle 4.1+` + `PostgreSQL 15`) sem violar requisitos do template nem expor credenciais.

## Regras de Preservação

1. Em `docker/Dockerfile`:
   - Mantenha `FROM php:8.1-apache`.
   - Preserve a instalação explícita das **9 extensões PHP obrigatórias**: `mbstring`, `curl`, `zip`, `simplexml`, `intl`, `pdo_pgsql`, `gd`, `opcache`, `sodium`.
   - Limpe `/var/lib/apt/lists/*` no mesmo bloco `RUN` e respeite boas práticas do `hadolint`.
2. Em `docker/docker-compose.yml`:
   - Nunca insira senhas, chaves ou tokens em texto literal. Use exclusivamente `${VAR_NAME}` para qualquer variável contendo `PASSWORD`, `SECRET`, `KEY` ou `TOKEN`.
   - Mantenha o `healthcheck` do serviço `db`, `depends_on` com `condition: service_healthy` no `moodle` e os volumes nomeados (`db_data`, `moodle_data`, `moodle_www`).
3. Em `docker/.env.example`:
   - Mantenha apenas valores ilustrativos e nunca versione um arquivo `docker/.env` com credenciais reais.

## Passos de Execução e Testes

1. **Validar sintaxe e lint (sem subir contêineres):**
   ```bash
   docker compose -f docker/docker-compose.yml config --quiet
   docker run --rm -i hadolint/hadolint < docker/Dockerfile
   ```
2. **Garantir proteção do `.env` local:**
   ```bash
   git check-ignore -v docker/.env
   ```
3. **Subir e testar o ambiente local (quando Docker Engine estiver ativo):**
   - Copie `docker/.env.example` para `docker/.env` (se ainda não existir) com senhas locais seguras.
   - Suba a stack dentro de `docker/`:
     ```bash
     docker compose up -d
     ```
   - Aguarde a inicialização inicial e execute o health check:
     ```bash
     ./scripts/health-check.sh http://localhost:8080
     ```
4. **Validar persistência em volumes nomeados:**
   - Execute `docker compose restart` em `docker/` e confirme com `./scripts/health-check.sh http://localhost:8080` que o Moodle continua saudável (`exit 0`).

## Validação via Suíte do Projeto

Se Python/pytest estiver instalado no ambiente, execute:

```bash
pytest tests/test_dockerfile_extensions.py tests/test_compose_no_hardcoded_creds.py tests/test_health_check.py -v
```
