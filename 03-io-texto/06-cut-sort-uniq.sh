#!/usr/bin/env bash
# =============================================================
# 06 - cut, sort, uniq, wc, head, tail
# Objetivo: ferramentas de texto para pipeline DevOps
# =============================================================

LOG_FILE="$(dirname "$0")/../ex.log"

echo "=== cut: extrair colunas ==="
# -d define delimitador, -f define campo(s)
echo "Usuários do sistema:"
cut -d: -f1 /etc/passwd | head -5

echo ""
echo "Extraindo campos 1 e 7 (usuário e shell):"
cut -d: -f1,7 /etc/passwd | head -5

echo ""
echo "cut por posição de caractere (-c):"
echo "Hello, World!" | cut -c1-5   # → Hello
echo "2026-03-26"    | cut -c1-4   # → 2026 (ano)

echo ""
echo "=== sort: ordenação ==="
FRUTAS="banana\nmaçã\nlaranja\nabacate\npêssego"
echo "Ordenação alfabética:"
printf "$FRUTAS" | sort

echo ""
echo "Ordem reversa (-r):"
printf "$FRUTAS" | sort -r

echo ""
echo "Ordenação numérica (-n):"
printf "10\n2\n30\n1\n20" | sort -n

echo ""
echo "sort por coluna (-k):"
echo "Ordenando ps por uso de CPU (coluna 3):"
ps aux | sort -k3 -rn | head -5 | awk '{print $1, $2, $3"%", $11}'

echo ""
echo "=== uniq: remover/contar duplicatas ==="
# uniq funciona melhor com dados ORDENADOS
echo "Removendo duplicatas:"
printf "a\nb\na\nc\nb\na" | sort | uniq

echo ""
echo "Contando ocorrências (-c):"
printf "a\nb\na\nc\nb\na" | sort | uniq -c | sort -rn

echo ""
if [ -f "$LOG_FILE" ]; then
    echo "Níveis de log únicos no ex.log:"
    grep -o '"level":"[^"]*"' "$LOG_FILE" | sort | uniq -c | sort -rn
fi

echo ""
echo "=== wc: contagem ==="
# -l linhas, -w palavras, -c bytes, -m caracteres
echo "Estatísticas do /etc/passwd:"
wc -l /etc/passwd
wc -w /etc/passwd

if [ -f "$LOG_FILE" ]; then
    echo ""
    echo "Estatísticas do ex.log:"
    wc -l "$LOG_FILE"
fi

echo ""
echo "=== head e tail ==="
echo "Primeiras 3 linhas do /etc/passwd:"
head -3 /etc/passwd

echo ""
echo "Últimas 3 linhas do /etc/passwd:"
tail -3 /etc/passwd

echo ""
echo "tail -f: monitorar arquivo em tempo real"
echo "(Não executado aqui — use: tail -f /var/log/syslog)"

echo ""
echo "=== Pipeline completo: top 5 IPs em log de acesso simulado ==="
printf "192.168.1.1\n10.0.0.5\n192.168.1.1\n10.0.0.5\n10.0.0.5\n192.168.1.2\n192.168.1.1" | \
    sort | uniq -c | sort -rn | head -3 | \
    awk '{printf "  %d acessos — IP: %s\n", $1, $2}'

# EXERCÍCIO:
# No ex.log, use um pipeline com cut/sort/uniq para:
# 1. Extrair todos os valores do campo "context"
# 2. Mostrar os 5 contexts mais frequentes com contagem
# Dica: grep -o '"context":"[^"]*"' | sort | uniq -c | sort -rn | head -5
