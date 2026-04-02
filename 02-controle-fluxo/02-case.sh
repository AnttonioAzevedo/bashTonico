#!/usr/bin/env bash
# =============================================================
# 02 - case/esac
# Objetivo: comparar uma variável contra múltiplos padrões
# =============================================================

echo "=== case básico ==="
# case é mais limpo que múltiplos if/elif para valores fixos
AMBIENTE="prod"

case "$AMBIENTE" in
    "dev")
        echo "Ambiente: Desenvolvimento"
        echo "Logs: verbose, debug habilitado"
        ;;
    "staging")
        echo "Ambiente: Staging"
        echo "Logs: info"
        ;;
    "prod")
        echo "Ambiente: Produção"
        echo "Logs: warn e error apenas"
        ;;
    *)
        echo "Ambiente desconhecido: $AMBIENTE"
        exit 1
        ;;
esac

echo ""
echo "=== case com múltiplos padrões (|) ==="
EXTENSAO="jpg"
case "$EXTENSAO" in
    jpg|jpeg|png|gif|webp)
        echo "$EXTENSAO → imagem"
        ;;
    mp4|avi|mkv|mov)
        echo "$EXTENSAO → vídeo"
        ;;
    sh|bash)
        echo "$EXTENSAO → script"
        ;;
    *)
        echo "$EXTENSAO → tipo desconhecido"
        ;;
esac

echo ""
echo "=== case com globs (wildcards) ==="
SERVICO="nginx"
case "$SERVICO" in
    nginx*|apache*)
        echo "$SERVICO → servidor web"
        ;;
    postgres*|mysql*|mongo*)
        echo "$SERVICO → banco de dados"
        ;;
    redis*|memcached*)
        echo "$SERVICO → cache"
        ;;
    *)
        echo "$SERVICO → serviço genérico"
        ;;
esac

echo ""
echo "=== Exemplo prático: menu simples ==="
OPCAO="2"
case "$OPCAO" in
    1) echo "Opção 1: Iniciar serviço" ;;
    2) echo "Opção 2: Parar serviço" ;;
    3) echo "Opção 3: Reiniciar serviço" ;;
    4) echo "Opção 4: Ver status" ;;
    *) echo "Opção inválida" ;;
esac

# EXERCÍCIO:
# Crie um case que recebe um argumento $1 com uma extensão de arquivo
# e imprime o tipo MIME correspondente:
#   .html → text/html
#   .json → application/json
#   .sh   → application/x-sh
#   outros → application/octet-stream
