#!/usr/bin/env bash
# =============================================================
# 02 - Pipes e Encadeamento de Comandos
# Objetivo: conectar comandos para processar dados em pipeline
# =============================================================

LOG_FILE="$(dirname "$0")/../ex.log"

echo "=== Pipe básico (|) ==="
# O pipe conecta stdout de um comando ao stdin do próximo
# É o coração do Unix: programas pequenos que fazem uma coisa bem

# Quantos processos estão rodando?
ps aux | wc -l

# Quais são os 5 maiores processos por memória?
echo ""
echo "Top 5 processos por memória:"
ps aux --sort=-%mem | head -6 | awk '{print $1, $2, $4"%", $11}'

echo ""
echo "=== Pipelines com o ex.log ==="
if [ -f "$LOG_FILE" ]; then
    # Contar linhas totais
    TOTAL=$(wc -l < "$LOG_FILE")
    echo "Total de linhas no log: $TOTAL"

    # Contar por nível de log
    echo ""
    echo "Contagem por nível:"
    grep -o '"level":"[^"]*"' "$LOG_FILE" | sort | uniq -c | sort -rn
fi

echo ""
echo "=== tee: bifurcar a saída ==="
# tee manda a saída para um arquivo E para stdout ao mesmo tempo
echo "Saída bifurcada:" | tee /tmp/tee-teste.txt
cat /tmp/tee-teste.txt
rm -f /tmp/tee-teste.txt

# Útil para logar e ver ao mesmo tempo:
# ./deploy.sh 2>&1 | tee deploy.log

echo ""
echo "=== xargs: construir argumentos ==="
# xargs pega linhas do stdin e as passa como argumento para outro comando
echo ""
echo "Arquivos .sh no projeto:"
find "$(dirname "$0")/.." -name "*.sh" | xargs ls -la 2>/dev/null | head -5

# Deletar arquivos .tmp (exemplo seguro):
echo "tmp1 tmp2 tmp3" | tr ' ' '\n' | xargs -I{} echo "Deletaria: {}.tmp"

echo ""
echo "=== Operadores && e || ==="
# && executa o próximo SOMENTE se o anterior teve sucesso (exit 0)
# || executa o próximo SOMENTE se o anterior falhou (exit != 0)

echo "Exemplos de encadeamento:"
[ -d "/tmp" ] && echo "/tmp existe" || echo "/tmp não existe"
[ -d "/nao-existe" ] && echo "existe" || echo "diretório não encontrado"

# Padrão de deploy: falha rápida
echo ""
echo "Simulando pipeline de deploy:"
echo "Verificando diretório..." && \
echo "Checando dependências..." && \
echo "Build concluído!" || \
echo "Deploy FALHOU em alguma etapa"

# EXERCÍCIO:
# Use o ex.log e um pipeline para:
# 1. Filtrar linhas com "warn"
# 2. Extrair apenas o campo "msg" de cada linha JSON
# 3. Mostrar as 5 mensagens mais frequentes
# Dica: grep | grep -o '"msg":"[^"]*"' | sort | uniq -c | sort -rn | head -5
