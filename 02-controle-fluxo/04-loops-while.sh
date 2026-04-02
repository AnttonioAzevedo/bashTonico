#!/usr/bin/env bash
# =============================================================
# 04 - Loops: while e until
# Objetivo: repetir operações enquanto uma condição for verdadeira
# =============================================================

echo "=== while básico ==="
CONTADOR=1
while [ $CONTADOR -le 5 ]; do
    echo "  Contagem: $CONTADOR"
    ((CONTADOR++))
done

echo ""
echo "=== while true + break (loop infinito controlado) ==="
# Padrão comum em scripts de menu e polling
TENTATIVAS=0
MAX=3
while true; do
    TENTATIVAS=$((TENTATIVAS + 1))
    echo "  Tentativa $TENTATIVAS de $MAX"

    if [ $TENTATIVAS -ge $MAX ]; then
        echo "  Máximo de tentativas atingido"
        break
    fi
done

echo ""
echo "=== until (oposto do while) ==="
# until executa ENQUANTO a condição for FALSA
VALOR=0
until [ $VALOR -ge 3 ]; do
    echo "  Valor atual: $VALOR"
    ((VALOR++))
done

echo ""
echo "=== Leitura de arquivo com while ==="
# Padrão DevOps muito comum: processar arquivos linha por linha
LOG_FILE="$(dirname "$0")/../ex.log"
if [ -f "$LOG_FILE" ]; then
    COUNT=0
    echo "Lendo as primeiras 5 linhas do ex.log:"
    while IFS= read -r LINHA; do
        COUNT=$((COUNT + 1))
        echo "  [$COUNT] ${LINHA:0:70}..."
        [ $COUNT -ge 5 ] && break
    done < "$LOG_FILE"
fi

echo ""
echo "=== while com pipe ==="
# Processar saída de um comando linha por linha
echo "Primeiros 3 processos do sistema:"
ps aux --no-header | head -3 | while read -r LINHA; do
    echo "  → $LINHA" | cut -c1-60
done

echo ""
echo "=== Simulação de polling (esperar serviço subir) ==="
# Padrão real de DevOps: esperar um serviço estar disponível
PORTA=8080
TIMEOUT=5
ELAPSED=0

echo "Simulando espera por serviço na porta $PORTA..."
while ! nc -z localhost $PORTA 2>/dev/null; do
    if [ $ELAPSED -ge $TIMEOUT ]; then
        echo "  Timeout! Serviço não disponível após ${TIMEOUT}s"
        break
    fi
    echo "  Aguardando... (${ELAPSED}s)"
    sleep 1
    ((ELAPSED++))
done

# EXERCÍCIO:
# Implemente um loop while que lê cada linha do ex.log
# e conta quantas linhas contêm a palavra "error" (case insensitive).
# Ao final, imprima: "Total de erros encontrados: X"
