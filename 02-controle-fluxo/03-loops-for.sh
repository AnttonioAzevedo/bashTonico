#!/usr/bin/env bash
# =============================================================
# 03 - Loops: for
# Objetivo: repetir operações com listas e ranges
# =============================================================

echo "=== for básico (lista) ==="
for ITEM in um dois tres quatro cinco; do
    echo "  Item: $ITEM"
done

echo ""
echo "=== for com range numérico ==="
for I in {1..5}; do
    echo "  Iteração: $I"
done

echo ""
echo "=== for com range e step ==="
for I in {0..20..5}; do  # de 0 a 20, de 5 em 5
    echo "  $I"
done

echo ""
echo "=== for estilo C ==="
for ((I=0; I<5; I++)); do
    echo "  i=$I"
done

echo ""
echo "=== for com arquivos ==="
echo "Scripts neste repositório:"
SCRIPT_DIR="$(dirname "$0")/.."
for SCRIPT in "$SCRIPT_DIR"/**/*.sh; do
    [ -f "$SCRIPT" ] && echo "  $(basename "$SCRIPT")"
done

echo ""
echo "=== for com substituição de comando ==="
echo "Processos do usuário atual:"
for PID in $(pgrep -u "$USER" | head -5); do
    NOME=$(ps -p "$PID" -o comm= 2>/dev/null)
    echo "  PID $PID → $NOME"
done

echo ""
echo "=== break e continue ==="
echo "Números de 1 a 10, pulando pares, parando no 7:"
for I in {1..10}; do
    [ $((I % 2)) -eq 0 ] && continue  # pula pares
    [ $I -gt 7 ] && break              # para no 7
    echo "  $I"
done

echo ""
echo "=== for com IFS customizado ==="
# IFS (Internal Field Separator) define o delimitador
IFS=":"
CAMINHO="/usr/bin:/usr/local/bin:/home/user/.local/bin"
echo "Diretórios no PATH de exemplo:"
for DIR in $CAMINHO; do
    echo "  $DIR"
done
unset IFS  # restaura o IFS padrão

# EXERCÍCIO:
# Use um for para criar uma lista de nomes de servidores:
#   web-server-01, web-server-02, ..., web-server-05
# Para cada um, simule uma verificação de ping imprimindo:
#   "Verificando web-server-01... OK"
