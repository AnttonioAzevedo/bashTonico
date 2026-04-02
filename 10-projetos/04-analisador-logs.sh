#!/usr/bin/env bash
# =============================================================================
# Projeto 4: Analisador de Logs
# Semana 10: Projetos Reais
# =============================================================================
# Projeto real: analisa arquivos de log (formato JSON ou texto),
# extrai estatísticas, identifica padrões e gera relatório.
# Usa ex.log do projeto como entrada.
# =============================================================================

set -euo pipefail

# =============================================================================
# CONFIGURAÇÃO
# =============================================================================
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOG_INPUT="${1:-${SCRIPT_DIR}/../ex.log}"
readonly RELATORIO_DIR="/tmp/analise-logs-$(date +%Y%m%d_%H%M%S)"

# Cores
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; BOLD='\033[1m'; NC='\033[0m'

# =============================================================================
# VALIDAÇÃO
# =============================================================================
if [[ ! -f "${LOG_INPUT}" ]]; then
    echo -e "${RED}ERRO: Arquivo de log não encontrado: ${LOG_INPUT}${NC}"
    echo "Uso: $0 [arquivo.log]"
    exit 1
fi

mkdir -p "${RELATORIO_DIR}"

# =============================================================================
# DETECÇÃO DE FORMATO
# =============================================================================
detectar_formato() {
    local linha
    linha=$(head -1 "${LOG_INPUT}")

    if echo "${linha}" | python3 -m json.tool &>/dev/null 2>&1; then
        echo "json"
    else
        echo "texto"
    fi
}

FORMATO=$(detectar_formato)
echo -e "${BLUE}Formato detectado: ${FORMATO}${NC}"

# =============================================================================
# ANÁLISE DE LOGS JSON
# =============================================================================
analisar_json() {
    echo -e "\n${BOLD}=== ANÁLISE DE LOGS JSON ===${NC}"

    local total
    total=$(wc -l < "${LOG_INPUT}")
    echo "Total de entradas: ${total}"

    # Contagem por nível (se campo 'level' existir)
    if grep -q '"level"' "${LOG_INPUT}" 2>/dev/null; then
        echo -e "\n${BOLD}Contagem por nível:${NC}"
        grep -o '"level":"[^"]*"' "${LOG_INPUT}" | \
            sort | uniq -c | sort -rn | \
            awk '{printf "  %-8s %s\n", $3, $1}' | \
            sed 's/"level"://g; s/"//g'
    fi

    # Top 10 mensagens mais frequentes
    if grep -q '"message"' "${LOG_INPUT}" 2>/dev/null; then
        echo -e "\n${BOLD}Top 10 mensagens mais frequentes:${NC}"
        grep -o '"message":"[^"]*"' "${LOG_INPUT}" | \
            sort | uniq -c | sort -rn | head -10 | \
            awk '{$1=$1; print "  " $1 "x - " substr($0, index($0,$2))}' | \
            sed 's/"message"://g; s/"//g'
    fi
}

# =============================================================================
# ANÁLISE DE LOGS TEXTO
# =============================================================================
analisar_texto() {
    echo -e "\n${BOLD}=== ANÁLISE DE LOGS TEXTO ===${NC}"

    local total
    total=$(wc -l < "${LOG_INPUT}")
    echo "Total de linhas: ${total}"

    # Detecção de níveis comuns
    echo -e "\n${BOLD}Contagem por nível:${NC}"
    for nivel in ERROR WARN WARNING INFO DEBUG CRITICAL; do
        local count
        count=$(grep -ci "${nivel}" "${LOG_INPUT}" 2>/dev/null || echo "0")
        if [[ ${count} -gt 0 ]]; then
            case "${nivel}" in
                ERROR|CRITICAL) printf "  ${RED}%-10s${NC} %d\n" "${nivel}" "${count}" ;;
                WARN|WARNING)   printf "  ${YELLOW}%-10s${NC} %d\n" "${nivel}" "${count}" ;;
                *)               printf "  ${GREEN}%-10s${NC} %d\n" "${nivel}" "${count}" ;;
            esac
        fi
    done

    # Linhas com erros
    echo -e "\n${BOLD}Últimos 10 erros:${NC}"
    grep -i "error\|critical\|fatal" "${LOG_INPUT}" | tail -10 | \
        while IFS= read -r linha; do
            echo -e "  ${RED}${linha}${NC}"
        done || echo "  Nenhum erro encontrado"

    # Endereços IP mais frequentes
    echo -e "\n${BOLD}Top 5 IPs mais frequentes:${NC}"
    grep -oE '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' "${LOG_INPUT}" | \
        sort | uniq -c | sort -rn | head -5 | \
        awk '{printf "  %-15s %d acessos\n", $2, $1}' || echo "  Nenhum IP encontrado"
}

# =============================================================================
# ANÁLISE TEMPORAL
# =============================================================================
analisar_temporal() {
    echo -e "\n${BOLD}=== ANÁLISE TEMPORAL ===${NC}"

    # Tenta extrair horas dos logs
    local horas
    horas=$(grep -oE '[0-2][0-9]:[0-5][0-9]:[0-5][0-9]' "${LOG_INPUT}" 2>/dev/null | \
        cut -d: -f1 | sort | uniq -c | sort -k2n || echo "")

    if [[ -n "${horas}" ]]; then
        echo "Distribuição por hora:"
        echo "${horas}" | awk '{
            barra=""
            for(i=0;i<$1/2;i++) barra=barra"█"
            printf "  %02d:00  %3d %s\n", $2, $1, barra
        }'
    else
        echo "  (sem timestamps reconhecíveis no formato HH:MM:SS)"
    fi
}

# =============================================================================
# GERAR RELATÓRIO
# =============================================================================
gerar_relatorio() {
    local arquivo_relatorio="${RELATORIO_DIR}/relatorio.txt"

    {
        echo "RELATÓRIO DE ANÁLISE DE LOGS"
        echo "Data: $(date)"
        echo "Arquivo: ${LOG_INPUT}"
        echo "Formato: ${FORMATO}"
        echo "========================================"

        wc -l < "${LOG_INPUT}" | xargs -I{} echo "Total de entradas: {}"

        echo ""
        echo "Tamanho do arquivo:"
        ls -lh "${LOG_INPUT}" | awk '{print "  " $5}'

    } > "${arquivo_relatorio}"

    echo -e "\n${GREEN}Relatório salvo: ${arquivo_relatorio}${NC}"
}

# =============================================================================
# EXECUÇÃO PRINCIPAL
# =============================================================================
main() {
    echo -e "${BOLD}========================================"
    echo "  ANALISADOR DE LOGS"
    echo -e "========================================${NC}"
    echo "Arquivo: ${LOG_INPUT}"
    echo "Relatório: ${RELATORIO_DIR}"

    if [[ "${FORMATO}" == "json" ]]; then
        analisar_json
    else
        analisar_texto
    fi

    analisar_temporal
    gerar_relatorio

    echo -e "\n${GREEN}${BOLD}Análise concluída!${NC}"
}

main "$@"
