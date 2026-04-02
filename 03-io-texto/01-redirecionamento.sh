#!/usr/bin/env bash
# =============================================================
# 01 - Redirecionamento de I/O
# Objetivo: controlar onde entrada e saída dos comandos vão parar
# =============================================================

TMPDIR_TEST="/tmp/bash-teste-$$"
mkdir -p "$TMPDIR_TEST"
trap "rm -rf $TMPDIR_TEST" EXIT  # limpa ao sair

echo "=== Redirecionamento de saída ==="
# > sobrescreve o arquivo
echo "linha 1" > "$TMPDIR_TEST/saida.txt"
echo "linha 2" > "$TMPDIR_TEST/saida.txt"   # sobrescreveu!
cat "$TMPDIR_TEST/saida.txt"

echo ""
# >> adiciona ao final (append)
echo "linha 1" > "$TMPDIR_TEST/append.txt"
echo "linha 2" >> "$TMPDIR_TEST/append.txt"
echo "linha 3" >> "$TMPDIR_TEST/append.txt"
echo "Com append:"
cat "$TMPDIR_TEST/append.txt"

echo ""
echo "=== Redirecionamento de erro (stderr) ==="
# 2> redireciona stderr (file descriptor 2)
ls /caminho/inexistente 2> "$TMPDIR_TEST/erros.txt"
echo "Erro capturado:"
cat "$TMPDIR_TEST/erros.txt"

# &> redireciona stdout E stderr juntos
ls /tmp /caminho/inexistente &> "$TMPDIR_TEST/tudo.txt"
echo "Stdout + Stderr:"
cat "$TMPDIR_TEST/tudo.txt"

echo ""
echo "=== /dev/null: lixo digital ==="
# Descarta saída que não interessa
ls /tmp > /dev/null          # descarta stdout
ls /nao-existe 2> /dev/null  # descarta stderr (suprime erros)
ls /tmp /nao-existe &> /dev/null  # descarta tudo

echo "Operações silenciosas concluídas (erros suprimidos)"

echo ""
echo "=== Redirecionamento de entrada ==="
# < usa arquivo como stdin
echo "conteudo do arquivo" > "$TMPDIR_TEST/input.txt"
CONTEUDO=$(cat < "$TMPDIR_TEST/input.txt")
echo "Lido do arquivo: $CONTEUDO"

echo ""
echo "=== Here Document (heredoc) ==="
# <<EOF permite escrever múltiplas linhas inline
cat <<EOF > "$TMPDIR_TEST/config.txt"
# Configuração gerada em $(date)
HOST=localhost
PORT=5432
DATABASE=mydb
EOF

echo "Config gerada:"
cat "$TMPDIR_TEST/config.txt"

echo ""
echo "=== Here String ==="
# <<< passa uma string como stdin
UPPER=$(tr '[:lower:]' '[:upper:]' <<< "hello devops")
echo "Uppercase: $UPPER"

# Contando palavras em uma string
WC=$(wc -w <<< "um dois tres quatro")
echo "Palavras: $WC"

# EXERCÍCIO:
# Escreva um script que gera um arquivo .env com 3 variáveis usando heredoc.
# Depois leia esse arquivo e imprima cada variável formatada.
