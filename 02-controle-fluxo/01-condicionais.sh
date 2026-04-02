#!/usr/bin/env bash
# =============================================================
# 01 - Condicionais (if/elif/else)
# Objetivo: tomar decisões baseadas em condições
# =============================================================

echo "=== if básico ==="
VALOR=10
if [ $VALOR -gt 5 ]; then
    echo "$VALOR é maior que 5"
fi

echo ""
echo "=== if/else ==="
USUARIO="admin"
if [ "$USUARIO" = "admin" ]; then
    echo "Acesso total concedido"
else
    echo "Acesso restrito"
fi

echo ""
echo "=== if/elif/else ==="
CARGA=75
if [ $CARGA -lt 50 ]; then
    echo "CPU: normal"
elif [ $CARGA -lt 80 ]; then
    echo "CPU: atenção ($CARGA%)"
else
    echo "CPU: CRÍTICO ($CARGA%) — verificar!"
fi

echo ""
echo "=== Operadores numéricos ==="
# -eq  igual
# -ne  diferente
# -gt  maior que
# -lt  menor que
# -ge  maior ou igual
# -le  menor ou igual
A=5; B=10
echo "A=$A, B=$B"
[ $A -eq $B ] && echo "A igual B"    || echo "A diferente B"
[ $A -lt $B ] && echo "A menor que B"

echo ""
echo "=== Operadores de string ==="
S1="bash"
S2="python"
[ "$S1" = "$S2" ]  && echo "iguais"  || echo "strings diferentes"
[ -z "" ]          && echo "string vazia"
[ -n "texto" ]     && echo "string não vazia"

echo ""
echo "=== Operadores de arquivo ==="
[ -f "/etc/hostname" ]  && echo "/etc/hostname existe (é um arquivo)"
[ -d "/tmp" ]           && echo "/tmp existe (é um diretório)"
[ -r "/etc/hostname" ]  && echo "/etc/hostname é legível"
[ -x "/bin/bash" ]      && echo "/bin/bash é executável"

echo ""
echo "=== [[ ]] — versão moderna (bash 4+) ==="
# Mais poderoso: suporta &&, ||, =~, sem necessidade de aspas em comparações
VERSAO="v2.1.0"
if [[ "$VERSAO" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "$VERSAO é uma versão semver válida"
fi

BRANCH="feature/login"
if [[ "$BRANCH" == feature/* ]]; then
    echo "Branch de feature detectada: $BRANCH"
fi

# EXERCÍCIO:
# Escreva uma condicional que verifica se um arquivo passado como $1 existe.
# Se existir, diga se é arquivo regular ou diretório.
# Se não existir, exiba uma mensagem de erro e saia com código 1.
