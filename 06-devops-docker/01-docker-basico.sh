#!/usr/bin/env bash
# =============================================================
# 01 - Docker: comandos essenciais
# Objetivo: gerenciar containers e imagens com bash
# =============================================================

echo "=== Verificando instalação do Docker ==="
if ! command -v docker &> /dev/null; then
    echo "Docker não encontrado. Instalação:"
    echo "  curl -fsSL https://get.docker.com | sh"
    echo "  sudo usermod -aG docker \$USER"
    exit 0
fi

echo "Docker versão: $(docker --version)"
echo "Docker Compose versão: $(docker compose version 2>/dev/null || echo 'não encontrado')"

echo ""
echo "=== Imagens ==="
echo "Imagens locais:"
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}\t{{.CreatedAt}}" 2>/dev/null | head -10

echo ""
echo "Comandos de imagem:"
echo "  docker pull nginx:alpine          → baixar imagem"
echo "  docker images                     → listar imagens"
echo "  docker rmi nginx:alpine           → remover imagem"
echo "  docker build -t meuapp:1.0 .      → construir imagem"
echo "  docker tag meuapp:1.0 meuapp:latest → criar tag"

echo ""
echo "=== Containers ==="
echo "Containers em execução:"
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null

echo ""
echo "Todos os containers (incluindo parados):"
docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}" 2>/dev/null | head -10

echo ""
echo "Comandos de container:"
echo "  docker run -d --name web -p 80:80 nginx      → iniciar em background"
echo "  docker run -it ubuntu bash                   → interativo"
echo "  docker start/stop/restart <container>"
echo "  docker exec -it <container> bash             → entrar no container"
echo "  docker logs <container>                      → ver logs"
echo "  docker logs -f <container>                   → follow logs"
echo "  docker rm <container>                        → remover container parado"
echo "  docker rm -f <container>                     → forçar remoção"

echo ""
echo "=== Inspecionar containers ==="
echo "Containers rodando:"
RUNNING=$(docker ps -q 2>/dev/null | wc -l)
TOTAL=$(docker ps -aq 2>/dev/null | wc -l)
echo "  Rodando: $RUNNING | Total: $TOTAL"

echo ""
echo "=== Script: verificar se container está saudável ==="
function container_saudavel {
    local NOME="$1"

    # Verifica se existe
    if ! docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q "^${NOME}$"; then
        echo "  [MISSING] Container '$NOME' não existe"
        return 2
    fi

    # Verifica se está rodando
    STATUS=$(docker inspect --format '{{.State.Status}}' "$NOME" 2>/dev/null)
    HEALTH=$(docker inspect --format '{{.State.Health.Status}}' "$NOME" 2>/dev/null)

    case "$STATUS" in
        "running")
            if [ "$HEALTH" = "healthy" ] || [ "$HEALTH" = "" ]; then
                echo "  [OK]   $NOME está rodando"
            else
                echo "  [WARN] $NOME está rodando mas health=$HEALTH"
            fi
            ;;
        "exited")
            CODE=$(docker inspect --format '{{.State.ExitCode}}' "$NOME" 2>/dev/null)
            echo "  [STOP] $NOME parou (exit code: $CODE)"
            ;;
        *)
            echo "  [UNKN] $NOME: status=$STATUS"
            ;;
    esac
}

echo "Verificando containers ativos:"
docker ps --format '{{.Names}}' 2>/dev/null | while read -r NOME; do
    container_saudavel "$NOME"
done

# EXERCÍCIO:
# Crie um script que:
# 1. Verifica se uma imagem existe localmente (docker images -q nome:tag)
# 2. Se não existir, faz o pull
# 3. Inicia um container com nome customizado
# 4. Verifica se subiu com sucesso
