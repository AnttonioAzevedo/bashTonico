#!/usr/bin/env bash
# =============================================================
# 05 - awk: processamento de campos e padrões
# Objetivo: extrair colunas, calcular totais e transformar dados tabulares
# =============================================================

LOG_FILE="$(dirname "$0")/../ex.log"

echo "=== awk: conceito básico ==="
# awk processa texto campo por campo
# $0 = linha inteira, $1 = 1º campo, $2 = 2º campo...
# NR = número da linha atual, NF = número de campos

echo "Campos do ps aux (usuário, PID, CPU, MEM, comando):"
ps aux | awk 'NR>1 {print "User:"$1, "PID:"$2, "CPU:"$3"%"}' | head -5

echo ""
echo "=== Separador de campo (-F) ==="
# Por padrão o separador é espaço/tab
# -F define um separador customizado

echo "Usuários do sistema (do /etc/passwd):"
awk -F: '{print $1, "→ shell:", $7}' /etc/passwd | head -5

echo ""
echo "=== Filtros com padrão ==="
# awk 'padrão {ação}'
echo "Processos do root:"
ps aux | awk '$1=="root" {print $11}' | head -5

echo ""
echo "=== BEGIN e END ==="
# BEGIN roda antes de processar qualquer linha
# END roda após processar todas as linhas
echo "Sumário de processos:"
ps aux | awk '
    BEGIN { total=0; print "=== Processos ===" }
    NR>1  { total++ }
    END   { print "Total de processos: " total }
'

echo ""
echo "=== Calculando totais ==="
echo "Uso total de CPU pelos processos:"
ps aux | awk 'NR>1 {cpu += $3} END {printf "CPU total: %.1f%%\n", cpu}'

echo ""
echo "=== awk com o ex.log ==="
if [ -f "$LOG_FILE" ]; then
    echo "Contando mensagens por nível (parseando JSON com awk):"
    awk -F'"' '
        {
            for(i=1; i<=NF; i++) {
                if ($i == "level") {
                    niveis[$(i+2)]++
                }
            }
        }
        END {
            for (n in niveis)
                printf "  %-10s %d\n", n, niveis[n]
        }
    ' "$LOG_FILE"
fi

echo ""
echo "=== printf em awk para formatação ==="
echo "Tabela formatada de processos:"
ps aux | awk 'NR<=6 {printf "%-15s %-8s %5s%%\n", $1, $2, $3}'

echo ""
echo "=== Variáveis e condições em awk ==="
echo "Processos consumindo mais de 0.5% de CPU:"
ps aux | awk 'NR>1 && $3+0 > 0.5 {print $1, $11, $3"%"}' | head -5

# EXERCÍCIO:
# Use awk no ex.log para:
# 1. Imprimir apenas as linhas onde o campo "level" é "warn"
# 2. Para essas linhas, extraia o campo "msg"
# 3. Imprima no formato: [WARN] <mensagem>
