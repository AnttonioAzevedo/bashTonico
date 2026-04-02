#!/usr/bin/env bash
# =============================================================
# 02 - Variáveis
# Objetivo: declarar, usar e entender escopo de variáveis
# =============================================================

# --- Declaração de variáveis ---
# Sem espaços ao redor do =
NOME="Tony"
VERSAO=1
PI=3.14

echo "Nome: $NOME"
echo "Versão: $VERSAO"
echo "PI: $PI"

# --- Variáveis de ambiente (sistema) ---
echo ""
echo "=== Variáveis de Ambiente ==="
echo "HOME: $HOME"
echo "USER: $USER"
echo "PATH: $PATH"
echo "HOSTNAME: $HOSTNAME"

# --- Substituição de comando ---
# $() executa um comando e captura a saída
DATA=$(date +%Y-%m-%d)
ARQUIVOS=$(ls | wc -l)
KERNEL=$(uname -r)

echo ""
echo "=== Substituição de Comando ==="
echo "Data de hoje: $DATA"
echo "Arquivos no dir: $ARQUIVOS"
echo "Kernel: $KERNEL"

# --- Aritmética ---
# Use $(( )) para operações matemáticas
A=10
B=3
echo ""
echo "=== Aritmética ==="
echo "Soma: $((A + B))"
echo "Subtração: $((A - B))"
echo "Multiplicação: $((A * B))"
echo "Divisão: $((A / B))"
echo "Módulo (resto): $((A % B))"

# --- Variáveis especiais ---
echo ""
echo "=== Variáveis Especiais ==="
echo "Nome do script: $0"
echo "PID do processo: $$"
echo "Último código de saída: $?"  # 0 = sucesso, diferente de 0 = erro

# --- readonly: torna uma variável imutável ---
readonly AMBIENTE="producao"
echo "Ambiente: $AMBIENTE"
# AMBIENTE="dev"  # isso causaria erro

# EXERCÍCIO:
# Crie uma variável com seu nome e outra com o ano atual (usando date).
# Imprima: "Meu nome é [nome] e estou estudando bash em [ano]."
