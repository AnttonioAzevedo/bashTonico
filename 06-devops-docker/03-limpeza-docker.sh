#!/usr/bin/env bash
# =============================================================
# 03 - Limpeza e Manutenção do Docker
# Objetivo: automatizar limpeza de recursos Docker não utilizados
# =============================================================

echo "=== Estado atual do Docker ==="
echo "Uso de disco:"
docker system df 2>/dev/null

echo ""
echo "=== Estratégias de limpeza ==="

echo ""
echo "--- Containers ---"
echo "Containers parados:"
docker ps -a --filter "status=exited" --format "  {{.Names}} ({{.Status}})" 2>/dev/null | head -10

echo ""
echo "Remover todos os containers parados:"
echo "  docker container prune -f"

echo ""
echo "--- Imagens ---"
echo "Imagens dangling (sem tag, não referenciadas):"
docker images -f "dangling=true" --format "  {{.ID}} {{.Repository}}:{{.Tag}}" 2>/dev/null | head -5

echo ""
echo "Remover imagens dangling:"
echo "  docker image prune -f"

echo ""
echo "Remover imagens não usadas por containers:"
echo "  docker image prune -a -f"

echo ""
echo "--- Volumes ---"
echo "Volumes não utilizados:"
docker volume ls -f "dangling=true" --format "  {{.Name}}" 2>/dev/null | head -5

echo ""
echo "--- Redes ---"
echo "Redes não utilizadas:"
docker network ls --filter "dangling=true" --format "  {{.Name}}" 2>/dev/null

echo ""
echo "=== docker system prune: limpeza geral ==="
echo "  docker system prune -f         → containers+imagens+redes não usados"
echo "  docker system prune -af        → inclui todas as imagens não usadas"
echo "  docker system prune -af --volumes  → inclui volumes (DESTRUTIVO!)"

echo ""
echo "=== Script de limpeza segura ==="
function limpeza_docker {
    local MODO="${1:-safe}"  # safe ou aggressive

    echo "=== Limpeza Docker (modo: $MODO) ==="
    echo ""

    echo "Removendo containers parados..."
    CONTAINERS=$(docker container prune -f 2>/dev/null | grep "Total reclaimed" || echo "Nenhum")
    echo "  $CONTAINERS"

    echo "Removendo imagens dangling..."
    IMAGENS=$(docker image prune -f 2>/dev/null | grep "Total reclaimed" || echo "Nenhum")
    echo "  $IMAGENS"

    echo "Removendo redes não utilizadas..."
    docker network prune -f 2>/dev/null | grep "deleted\|Nenhum" | head -5

    if [ "$MODO" = "aggressive" ]; then
        echo ""
        echo "[AVISO] Modo agressivo: removendo TODAS as imagens não usadas..."
        read -r -p "Confirmar? (s/N): " CONFIRM
        if [[ "$CONFIRM" =~ ^[sS]$ ]]; then
            docker image prune -af 2>/dev/null
            echo "Imagens não utilizadas removidas"
        else
            echo "Cancelado."
        fi
    fi

    echo ""
    echo "Espaço atual:"
    docker system df 2>/dev/null
}

echo "Função 'limpeza_docker' disponível"
echo "Uso:"
echo "  limpeza_docker         → limpeza segura"
echo "  limpeza_docker aggressive → limpeza completa (pede confirmação)"

echo ""
echo "=== Cron para limpeza automática ==="
echo "Adicionar ao crontab para limpeza semanal:"
echo "  0 3 * * 0 docker container prune -f && docker image prune -f >> /var/log/docker-cleanup.log 2>&1"

# EXERCÍCIO:
# Crie um script que:
# 1. Lista todos os containers com mais de 7 dias de criação (--filter)
# 2. Para cada um, pergunta se deve ser removido (ou use um flag -y para forçar)
# 3. Remove os confirmados e exibe um resumo
