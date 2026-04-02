#!/usr/bin/env bash
# =============================================================
# 05 - Arrays
# Objetivo: trabalhar com listas e dicionários em bash
# =============================================================

echo "=== Array indexado ==="
# Declaração
SERVIDORES=("web-01" "web-02" "db-01" "cache-01")

# Acesso por índice (começa em 0)
echo "Primeiro: ${SERVIDORES[0]}"
echo "Terceiro: ${SERVIDORES[2]}"

# Todos os elementos
echo "Todos: ${SERVIDORES[@]}"

# Comprimento
echo "Total: ${#SERVIDORES[@]}"

echo ""
echo "=== Operações em arrays ==="
# Adicionar elemento
SERVIDORES+=("monitor-01")
echo "Após adicionar: ${SERVIDORES[@]}"

# Remover elemento (unset)
unset 'SERVIDORES[1]'  # remove web-02
echo "Após remover índice 1: ${SERVIDORES[@]}"

# Slice (subarray)
echo "Índices 1 a 2: ${SERVIDORES[@]:1:2}"

echo ""
echo "=== Iterando sobre arrays ==="
AMBIENTES=("dev" "staging" "prod")

echo "Iterando com índice:"
for I in "${!AMBIENTES[@]}"; do
    echo "  [$I] ${AMBIENTES[$I]}"
done

echo ""
echo "Iterando sobre valores:"
for AMBIENTE in "${AMBIENTES[@]}"; do
    echo "  Verificando $AMBIENTE..."
done

echo ""
echo "=== Array associativo (dicionário) ==="
# Requer bash 4+ e declare -A
declare -A PORTAS
PORTAS["http"]=80
PORTAS["https"]=443
PORTAS["postgres"]=5432
PORTAS["redis"]=6379
PORTAS["mongodb"]=27017

echo "Portas dos serviços:"
for SERVICO in "${!PORTAS[@]}"; do
    echo "  $SERVICO → porta ${PORTAS[$SERVICO]}"
done

echo ""
echo "Busca no dicionário:"
SERVICO="https"
echo "Porta do $SERVICO: ${PORTAS[$SERVICO]}"

echo ""
echo "=== Casos de uso DevOps ==="

# Lista de hosts para verificar
HOSTS=("api.exemplo.com" "db.exemplo.com" "cache.exemplo.com")
echo "Verificando conectividade dos hosts:"
for HOST in "${HOSTS[@]}"; do
    if ping -c 1 -W 1 "$HOST" > /dev/null 2>&1; then
        echo "  [OK]   $HOST"
    else
        echo "  [FAIL] $HOST (sem resposta)"
    fi
done

echo ""
# Construir array a partir de saída de comando
echo "Processos bash como array:"
mapfile -t PIDS_BASH < <(pgrep bash)
echo "  PIDs: ${PIDS_BASH[@]}"
echo "  Total: ${#PIDS_BASH[@]}"

echo ""
echo "=== Verificar se elemento existe no array ==="
function array_contem {
    local BUSCA="$1"
    shift
    local ELEMENTO
    for ELEMENTO in "$@"; do
        [ "$ELEMENTO" = "$BUSCA" ] && return 0
    done
    return 1
}

AMBIENTES_VALIDOS=("dev" "staging" "prod")
ENTRADA="staging"

if array_contem "$ENTRADA" "${AMBIENTES_VALIDOS[@]}"; then
    echo "Ambiente '$ENTRADA' é válido"
else
    echo "Ambiente '$ENTRADA' é inválido"
fi

# EXERCÍCIO:
# Crie um array associativo com 4 variáveis de ambiente de configuração.
# Ex: APP_HOST, APP_PORT, DB_HOST, DB_PORT
# Itere sobre elas e imprima no formato: EXPORT KEY=VALUE
