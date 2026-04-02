#!/usr/bin/env bash
# =============================================================
# 03 - Parâmetros de Script
# Objetivo: receber e processar argumentos passados ao script
# =============================================================

# Parâmetros posicionais: $1, $2, $3...
# Uso: ./03-parametros.sh arg1 arg2 arg3

echo "=== Parâmetros Posicionais ==="
echo "Script: $0"        # nome do script
echo "1º argumento: $1"
echo "2º argumento: $2"
echo "3º argumento: $3"

echo ""
echo "=== Metadados dos Parâmetros ==="
echo "Total de argumentos: $#"   # número de args
echo "Todos os args (\$*): $*"   # todos como uma string
echo "Todos os args (\$@): $@"   # todos como lista separada

# --- Verificação de argumentos ---
# Boa prática: sempre validar se os args necessários foram passados
echo ""
echo "=== Validação ==="
if [ -z "$1" ]; then
    echo "ERRO: Nenhum argumento fornecido!"
    echo "Uso: $0 <nome> <ambiente>"
    exit 1
fi

echo "Olá, $1!"

# --- Iterando sobre todos os argumentos ---
echo ""
echo "=== Iterando sobre \$@ ==="
for arg in "$@"; do
    echo "  - $arg"
done

# --- shift: desloca os argumentos ---
# shift descarta $1 e move $2 → $1, $3 → $2, etc.
echo ""
echo "=== Usando shift ==="
echo "Antes do shift: \$1=$1, \$2=$2"
shift
echo "Após o shift: \$1=$1, \$2=$2"

# --- $? código de saída ---
ls /tmp > /dev/null 2>&1
echo ""
echo "Código de saída do último comando: $?"  # 0 = sucesso

# EXERCÍCIO:
# Crie um script que receba 2 números como argumento e imprima a soma.
# Valide que exatamente 2 argumentos foram passados.
# Uso esperado: ./03-parametros.sh 10 20 → "Soma: 30"
