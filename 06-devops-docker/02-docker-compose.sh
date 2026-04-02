#!/usr/bin/env bash
# =============================================================
# 02 - Docker Compose com scripts bash
# Objetivo: automatizar workflows de Docker Compose
# =============================================================

echo "=== Docker Compose: essencial ==="
echo ""
echo "Comandos principais:"
echo "  docker compose up -d          → subir em background"
echo "  docker compose up --build -d  → rebuild + subir"
echo "  docker compose down           → derrubar (mantém volumes)"
echo "  docker compose down -v        → derrubar + apagar volumes"
echo "  docker compose ps             → status dos serviços"
echo "  docker compose logs -f        → seguir todos os logs"
echo "  docker compose logs -f web    → logs de serviço específico"
echo "  docker compose exec web bash  → entrar em serviço"
echo "  docker compose restart web    → reiniciar serviço"
echo "  docker compose pull           → atualizar todas as imagens"

echo ""
echo "=== Template docker-compose.yml ==="
cat <<'EOF'
# docker-compose.yml — exemplo completo
version: '3.9'

services:
  app:
    image: node:20-alpine
    container_name: meu-app
    working_dir: /app
    volumes:
      - .:/app
      - /app/node_modules
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
      - DATABASE_URL=postgres://user:pass@db:5432/myapp
    depends_on:
      db:
        condition: service_healthy
    restart: unless-stopped

  db:
    image: postgres:16-alpine
    container_name: meu-db
    environment:
      POSTGRES_USER: user
      POSTGRES_PASSWORD: pass
      POSTGRES_DB: myapp
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD", "pg_isready", "-U", "user"]
      interval: 10s
      timeout: 5s
      retries: 5
    restart: unless-stopped

volumes:
  postgres_data:
EOF

echo ""
echo "=== Script de deploy com Docker Compose ==="
function compose_deploy {
    local COMPOSE_FILE="${1:-docker-compose.yml}"
    local SERVICO="${2:-}"

    if [ ! -f "$COMPOSE_FILE" ]; then
        echo "[ERRO] $COMPOSE_FILE não encontrado"
        return 1
    fi

    echo "[INFO] Fazendo pull das imagens..."
    docker compose -f "$COMPOSE_FILE" pull $SERVICO

    echo "[INFO] Subindo serviços..."
    docker compose -f "$COMPOSE_FILE" up -d --build $SERVICO

    echo "[INFO] Status dos serviços:"
    docker compose -f "$COMPOSE_FILE" ps

    echo "[INFO] Deploy concluído!"
}

echo "Função 'compose_deploy' definida"
echo "Uso: compose_deploy docker-compose.yml [servico]"

echo ""
echo "=== Aguardar serviço ficar saudável ==="
function aguardar_saudavel {
    local SERVICO="$1"
    local COMPOSE_FILE="${2:-docker-compose.yml}"
    local TIMEOUT="${3:-60}"
    local ELAPSED=0

    echo "Aguardando $SERVICO ficar saudável (timeout: ${TIMEOUT}s)..."

    while [ $ELAPSED -lt $TIMEOUT ]; do
        STATUS=$(docker compose -f "$COMPOSE_FILE" ps "$SERVICO" 2>/dev/null | grep -o 'healthy\|running')

        if [ "$STATUS" = "healthy" ] || [ "$STATUS" = "running" ]; then
            echo "  [OK] $SERVICO está pronto! (${ELAPSED}s)"
            return 0
        fi

        echo "  Aguardando... ${ELAPSED}s (status: ${STATUS:-desconhecido})"
        sleep 5
        ELAPSED=$((ELAPSED + 5))
    done

    echo "  [TIMEOUT] $SERVICO não ficou pronto em ${TIMEOUT}s"
    return 1
}

echo "Função 'aguardar_saudavel' definida"
echo "Uso: aguardar_saudavel postgres ./docker-compose.yml 60"

# EXERCÍCIO:
# Crie um script de rollback que:
# 1. Salva a imagem atual de um serviço (docker compose images)
# 2. Para o serviço
# 3. Faz pull da versão anterior (passada como argumento)
# 4. Sobe o serviço com a versão anterior
# 5. Verifica se subiu com sucesso
