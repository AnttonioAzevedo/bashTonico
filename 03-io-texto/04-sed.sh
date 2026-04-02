#!/usr/bin/env bash
# =============================================================
# 04 - sed: editor de stream
# Objetivo: substituir, deletar e transformar texto em fluxo
# =============================================================

TMPDIR_TEST="/tmp/sed-teste-$$"
mkdir -p "$TMPDIR_TEST"
trap "rm -rf $TMPDIR_TEST" EXIT

# Criar arquivo de exemplo
cat <<'EOF' > "$TMPDIR_TEST/config.env"
DB_HOST=localhost
DB_PORT=5432
DB_NAME=myapp_dev
APP_ENV=development
APP_PORT=3000
DEBUG=true
LOG_LEVEL=debug
EOF

echo "=== Arquivo original ==="
cat "$TMPDIR_TEST/config.env"

echo ""
echo "=== s/padrão/substituto/flags — substituição ==="
# Sintaxe: sed 's/ANTIGO/NOVO/flags'
# g = global (todas as ocorrências na linha)
# i = case insensitive
# p = print a linha modificada

# Substituir sem modificar o arquivo (saída no stdout)
echo "Trocando dev por prod:"
sed 's/dev/prod/g' "$TMPDIR_TEST/config.env"

echo ""
echo "Apenas a primeira ocorrência por linha (sem g):"
echo "aaa bbb aaa" | sed 's/aaa/XXX/'   # → XXX bbb aaa

echo ""
echo "=== -i: edição in-place (modifica o arquivo) ==="
# Copia antes de modificar!
cp "$TMPDIR_TEST/config.env" "$TMPDIR_TEST/config.prod.env"
sed -i 's/development/production/g' "$TMPDIR_TEST/config.prod.env"
sed -i 's/debug/info/g'             "$TMPDIR_TEST/config.prod.env"
sed -i 's/DEBUG=true/DEBUG=false/g' "$TMPDIR_TEST/config.prod.env"

echo "Arquivo modificado:"
cat "$TMPDIR_TEST/config.prod.env"

echo ""
echo "=== d: deletar linhas ==="
echo "Removendo linhas com DEBUG e LOG_LEVEL:"
sed '/DEBUG\|LOG_LEVEL/d' "$TMPDIR_TEST/config.env"

echo ""
echo "Removendo linhas em branco:"
printf "linha1\n\nlinha2\n\nlinha3\n" | sed '/^$/d'

echo ""
echo "=== p: imprimir (com -n suprime saída padrão) ==="
echo "Apenas linhas com DB_:"
sed -n '/DB_/p' "$TMPDIR_TEST/config.env"

echo ""
echo "=== Endereços de linha ==="
# sed 'N,Mc' aplica o comando às linhas N até M
echo "Linhas 2 a 4:"
sed -n '2,4p' "$TMPDIR_TEST/config.env"

echo ""
echo "=== Múltiplos comandos com -e ==="
echo "Múltiplas substituições:"
sed -e 's/localhost/db.prod.internal/g' \
    -e 's/5432/5433/g' \
    "$TMPDIR_TEST/config.env" | grep DB_

echo ""
echo "=== Caso de uso DevOps: atualizar versão em docker-compose ==="
EXEMPLO='    image: myapp:1.2.3'
echo "Original: $EXEMPLO"
echo "Atualizado: $(echo "$EXEMPLO" | sed 's/:[0-9]\+\.[0-9]\+\.[0-9]\+/:2.0.0/')"

# EXERCÍCIO:
# Usando sed, transforme o config.env para:
# 1. Adicionar um prefixo "MYAPP_" em todas as variáveis
# 2. Remover linhas que começam com # (comentários)
# Dica: sed 's/^/MYAPP_/' e sed '/^#/d'
