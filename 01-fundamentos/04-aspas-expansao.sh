#!/usr/bin/env bash
# =============================================================
# 04 - Aspas e Expansão
# Objetivo: entender a diferença entre aspas e tipos de expansão
# =============================================================

NOME="DevOps"

echo "=== Tipos de Aspas ==="

# Aspas duplas: expandem variáveis e $()
echo "Olá, $NOME!"           # → Olá, DevOps!
echo "Data: $(date +%Y)"     # → Data: 2026

# Aspas simples: literal — NADA é expandido
echo 'Olá, $NOME!'           # → Olá, $NOME! (literal)
echo 'Data: $(date +%Y)'     # → Data: $(date +%Y) (literal)

# Sem aspas: expansão + word splitting (perigoso com espaços)
ARQUIVO="meu arquivo.txt"
# rm $ARQUIVO  → tentaria remover "meu" e "arquivo.txt" separados!
# rm "$ARQUIVO"  → correto: trata como um único argumento

echo ""
echo "=== Expansão de Chaves (Brace Expansion) ==="
echo {1..5}              # → 1 2 3 4 5
echo {a..e}              # → a b c d e
echo arquivo{1,2,3}.log  # → arquivo1.log arquivo2.log arquivo3.log
echo {01..05}            # → 01 02 03 04 05 (com zero à esquerda)

# Útil para criar múltiplos diretórios de uma vez:
# mkdir -p projeto/{src,tests,docs,scripts}

echo ""
echo "=== Expansão Aritmética ==="
echo $((2 ** 10))        # → 1024 (potência)
echo $((100 / 3))        # → 33 (divisão inteira)
echo $((100 % 3))        # → 1 (módulo)

# Incremento/decremento
N=5
((N++))
echo "N após ++: $N"     # → 6
((N+=10))
echo "N após +=10: $N"   # → 16

echo ""
echo "=== Expansão de Variáveis (Parameter Expansion) ==="
VAR="  hello world  "

echo "${#VAR}"                     # comprimento da string
echo "${VAR^^}"                    # MAIÚSCULAS
echo "${VAR,,}"                    # minúsculas
echo "${VAR// /_}"                 # substitui espaços por _
echo "${VAR:2:5}"                  # substring: posição 2, 5 chars

# Valor padrão se variável não definida:
INDEFINIDA=""
echo "${INDEFINIDA:-valor_padrao}" # → valor_padrao (não altera $INDEFINIDA)
echo "${INDEFINIDA:=atribuido}"    # → atribuido (E atribui à variável)

# EXERCÍCIO:
# Usando brace expansion, gere os nomes:
#   server-prod-01, server-prod-02, server-prod-03
# Em uma única linha com echo.
