#!/usr/bin/env bash
# =============================================================
# 05 - Leitura de Input do Usuário
# Objetivo: capturar entrada interativa e de arquivos
# =============================================================

echo "=== read básico ==="
# read captura uma linha de input e armazena na variável
echo "Digite seu nome:"
read NOME
echo "Olá, $NOME!"

echo ""
echo "=== read -p (prompt inline) ==="
read -p "Digite seu ambiente (dev/staging/prod): " AMBIENTE
echo "Ambiente escolhido: $AMBIENTE"

echo ""
echo "=== read -s (senha — sem eco na tela) ==="
read -s -p "Digite uma senha: " SENHA
echo ""  # pula linha após senha (read -s não adiciona \n)
echo "Senha capturada (tamanho: ${#SENHA} chars)"

echo ""
echo "=== read -t (timeout) ==="
if read -t 5 -p "Você tem 5 segundos para responder (s/n): " RESPOSTA; then
    echo "Respondeu: $RESPOSTA"
else
    echo "Tempo esgotado! Usando padrão: n"
    RESPOSTA="n"
fi

echo ""
echo "=== read múltiplas variáveis ==="
# read divide o input pelos espaços em variáveis separadas
read -p "Digite nome e sobrenome: " PRIMEIRO ULTIMO
echo "Primeiro: $PRIMEIRO | Último: $ULTIMO"

echo ""
echo "=== Leitura de arquivo linha por linha ==="
# Usando o ex.log do repositório (primeiras 3 linhas)
LOG_FILE="$(dirname "$0")/../ex.log"
if [ -f "$LOG_FILE" ]; then
    echo "Primeiras 3 linhas do ex.log:"
    COUNT=0
    while IFS= read -r LINHA; do
        COUNT=$((COUNT + 1))
        echo "  Linha $COUNT: ${LINHA:0:80}..."
        [ $COUNT -ge 3 ] && break
    done < "$LOG_FILE"
else
    echo "(ex.log não encontrado — ajuste o caminho)"
fi

# EXERCÍCIO:
# Crie um script que peça ao usuário: nome, idade e cidade.
# Depois imprima um resumo formatado com essas informações.
