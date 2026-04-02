#!/usr/bin/env bash
# =============================================================
# 03 - grep: busca em texto
# Objetivo: filtrar e encontrar padrões em arquivos e streams
# =============================================================

LOG_FILE="$(dirname "$0")/../ex.log"
[ ! -f "$LOG_FILE" ] && echo "ex.log não encontrado" && exit 1

echo "=== grep básico ==="
echo "Linhas com 'warn':"
grep "warn" "$LOG_FILE" | head -3

echo ""
echo "=== Flags essenciais ==="
# -i  case insensitive
echo "Case insensitive (-i):"
grep -i "WARN" "$LOG_FILE" | wc -l
echo "ocorrências (igual ao anterior)"

# -c  conta ocorrências
echo ""
echo "Contagem de ocorrências (-c):"
echo "  warn: $(grep -c '"level":"warn"' "$LOG_FILE")"
echo "  info: $(grep -c '"level":"info"' "$LOG_FILE")"

# -n  mostra número da linha
echo ""
echo "Com número de linha (-n), primeiros 3:"
grep -n '"level":"warn"' "$LOG_FILE" | head -3

# -v  inverte (linhas que NÃO contêm o padrão)
echo ""
echo "Linhas sem 'info' (-v), total:"
grep -vc '"level":"info"' "$LOG_FILE"

# -l  mostra apenas nomes de arquivo (útil com múltiplos arquivos)
echo ""
echo "Arquivos .sh que contêm 'echo':"
grep -rl "echo" "$(dirname "$0")/.." --include="*.sh" | head -5

echo ""
echo "=== Contexto ao redor do match ==="
# -A N  N linhas depois (After)
# -B N  N linhas antes (Before)
# -C N  N linhas antes e depois (Context)
echo "Match com 1 linha de contexto (-C 1):"
grep -C 1 '"level":"warn"' "$LOG_FILE" | head -9

echo ""
echo "=== Extended Regex (-E) ==="
# -E habilita expressões regulares estendidas
echo "Linhas com 'warn' ou 'error':"
grep -E '"level":"(warn|error)"' "$LOG_FILE" | wc -l

echo ""
echo "Linhas que começam com { (JSON):"
grep -cE '^\{' "$LOG_FILE"

echo ""
echo "=== grep -o: extrai apenas o match ==="
echo "Extraindo apenas os valores de 'msg':"
grep -o '"msg":"[^"]*"' "$LOG_FILE" | head -5 | sed 's/"msg"://g'

echo ""
echo "=== grep com pipe ==="
echo "Processos do bash:"
ps aux | grep bash | grep -v grep

# EXERCÍCIO:
# No ex.log, use grep para:
# 1. Contar quantas linhas têm o campo "context" preenchido (não vazio)
# 2. Extrair todos os valores únicos de "service" presentes no log
# Dica para #2: grep -o '"service":"[^"]*"' | sort -u
