#!/usr/bin/env bash
# =============================================================
# 04 - Health Checks e Monitoramento de Containers
# Objetivo: verificar saúde de serviços e agir em caso de falha
# =============================================================

echo "=== Health check com curl ==="
# Padrão mais comum: verificar endpoint HTTP
function check_http {
    local URL="$1"
    local TIMEOUT="${2:-5}"
    local HTTP_CODE

    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time "$TIMEOUT" "$URL" 2>/dev/null)

    if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
        echo "  [OK]   $URL (HTTP $HTTP_CODE)"
        return 0
    else
        echo "  [FAIL] $URL (HTTP ${HTTP_CODE:-timeout})"
        return 1
    fi
}

echo "Verificando endpoints locais comuns:"
check_http "http://localhost:80"
check_http "http://localhost:8080/health"
check_http "http://localhost:3000"

echo ""
echo "=== Health check de porta TCP ==="
function check_porta {
    local HOST="$1"
    local PORTA="$2"
    local TIMEOUT="${3:-3}"

    if nc -z -w "$TIMEOUT" "$HOST" "$PORTA" 2>/dev/null; then
        echo "  [OK]   $HOST:$PORTA está acessível"
        return 0
    else
        echo "  [FAIL] $HOST:$PORTA sem resposta"
        return 1
    fi
}

echo "Verificando portas comuns:"
check_porta "localhost" "22"
check_porta "localhost" "5432"
check_porta "localhost" "6379"
check_porta "localhost" "27017"

echo ""
echo "=== Aguardar serviço estar pronto ==="
function aguardar_porta {
    local HOST="$1"
    local PORTA="$2"
    local TIMEOUT="${3:-30}"
    local INTERVAL="${4:-2}"
    local ELAPSED=0

    echo "Aguardando $HOST:$PORTA (timeout: ${TIMEOUT}s)..."

    while [ $ELAPSED -lt $TIMEOUT ]; do
        if nc -z -w 1 "$HOST" "$PORTA" 2>/dev/null; then
            echo "  [OK] $HOST:$PORTA respondendo após ${ELAPSED}s"
            return 0
        fi
        sleep "$INTERVAL"
        ELAPSED=$((ELAPSED + INTERVAL))
        echo "  ... ${ELAPSED}s"
    done

    echo "  [TIMEOUT] $HOST:$PORTA não respondeu em ${TIMEOUT}s"
    return 1
}

echo "Exemplo de uso em script de startup:"
echo "  aguardar_porta localhost 5432 60 && echo 'PostgreSQL pronto!'"

echo ""
echo "=== Monitoramento contínuo ==="
function monitorar_servicos {
    local INTERVALO="${1:-30}"
    declare -A SERVICOS=(
        ["web"]="http://localhost:80"
        ["api"]="http://localhost:8080/health"
    )

    echo "Monitorando serviços a cada ${INTERVALO}s... (Ctrl+C para parar)"

    while true; do
        echo ""
        echo "=== $(date '+%Y-%m-%d %H:%M:%S') ==="
        for NOME in "${!SERVICOS[@]}"; do
            check_http "${SERVICOS[$NOME]}" 3 | sed "s/^\s*/  $NOME → /"
        done
        sleep "$INTERVALO"
    done
}

echo ""
echo "=== HEALTHCHECK no Dockerfile ==="
cat <<'EOF'
# Exemplo de HEALTHCHECK em Dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Para API Node.js:
HEALTHCHECK --interval=15s --timeout=5s \
    CMD node -e "require('http').get('http://localhost:3000/health', (r) => r.statusCode === 200 ? process.exit(0) : process.exit(1))"
EOF

echo ""
echo "=== Script completo de health check de stack ==="
function healthcheck_stack {
    local PASSOU=0
    local FALHOU=0

    echo "=== Health Check da Stack ==="
    echo "Timestamp: $(date -Iseconds)"
    echo ""

    # Containers Docker
    echo "Containers Docker:"
    docker ps --format "{{.Names}}\t{{.Status}}" 2>/dev/null | while IFS=$'\t' read -r NOME STATUS; do
        if echo "$STATUS" | grep -q "^Up"; then
            echo "  [OK]   $NOME ($STATUS)"
            ((PASSOU++))
        else
            echo "  [FAIL] $NOME ($STATUS)"
            ((FALHOU++))
        fi
    done

    echo ""
    echo "Sumário: $PASSOU OK | $FALHOU FALHOU"
}

healthcheck_stack

# EXERCÍCIO:
# Crie um script de health check completo que:
# 1. Verifica N serviços HTTP passados como argumentos
# 2. Registra resultados em /tmp/healthcheck.log com timestamp
# 3. Se qualquer serviço falhar, envia uma notificação (pode ser um echo simulando email)
# 4. Retorna exit code 1 se houver qualquer falha
