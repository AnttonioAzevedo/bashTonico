#!/usr/bin/env bash
# =============================================================================
# Projeto 2: Monitorador de Sistema com Alertas
# Semana 10: Projetos Reais
# =============================================================================
# Projeto real: coleta métricas do sistema (CPU, memória, disco, load),
# verifica limiares configuráveis e envia alertas. Modo contínuo para
# monitoramento em tempo real ou modo one-shot para cron.
# =============================================================================

set -euo pipefail

# =============================================================================
# CONFIGURAÇÃO DE LIMIARES
# =============================================================================
readonly LIMIAR_CPU="${LIMIAR_CPU:-80}"        # % de CPU
readonly LIMIAR_MEM="${LIMIAR_MEM:-85}"        # % de memória
readonly LIMIAR_DISCO="${LIMIAR_DISCO:-90}"    # % de disco
readonly LIMIAR_LOAD="${LIMIAR_LOAD:-4}"       # load average (1min)
readonly INTERVALO="${INTERVALO:-5}"           # segundos entre coletas
readonly MODO="${MODO:-oneshot}"               # oneshot ou continuo

# Alertas
readonly ALERTA_EMAIL="${ALERTA_EMAIL:-}"      # Email para alertas (vazio = desabilitado)
readonly ALERTA_SLACK="${ALERTA_SLACK:-}"      # Webhook Slack (vazio = desabilitado)

# Cores
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; BOLD='\033[1m'; NC='\033[0m'

# =============================================================================
# COLETA DE MÉTRICAS
# =============================================================================

obter_cpu_percent() {
    # Calcula uso de CPU pela diferença de /proc/stat
    local idle1 total1 idle2 total2

    read -r _ user1 nice1 system1 idle1 iowait1 irq1 softirq1 _ < /proc/stat
    total1=$((user1 + nice1 + system1 + idle1 + iowait1 + irq1 + softirq1))

    sleep 0.5

    read -r _ user2 nice2 system2 idle2 iowait2 irq2 softirq2 _ < /proc/stat
    total2=$((user2 + nice2 + system2 + idle2 + iowait2 + irq2 + softirq2))

    local delta_idle=$(( idle2 - idle1 ))
    local delta_total=$(( total2 - total1 ))

    if [[ ${delta_total} -eq 0 ]]; then
        echo "0"
        return
    fi

    echo $(( 100 * (delta_total - delta_idle) / delta_total ))
}

obter_memoria_percent() {
    awk '/MemTotal/{total=$2} /MemAvailable/{disponivel=$2}
         END{print int((total-disponivel)*100/total)}' /proc/meminfo
}

obter_disco_percent() {
    local ponto="${1:-/}"
    df "${ponto}" | awk 'NR==2 {gsub(/%/,""); print $5}'
}

obter_load_average() {
    awk '{print $1}' /proc/loadavg
}

# =============================================================================
# FORMATAÇÃO DE ALERTA
# =============================================================================

status_cor() {
    local valor="${1}"
    local limiar="${2}"

    if [[ "${valor}" -ge "${limiar}" ]]; then
        echo -e "${RED}${valor}%${NC}"
    elif [[ "${valor}" -ge $((limiar - 15)) ]]; then
        echo -e "${YELLOW}${valor}%${NC}"
    else
        echo -e "${GREEN}${valor}%${NC}"
    fi
}

# =============================================================================
# ENVIO DE ALERTAS
# =============================================================================

enviar_alerta() {
    local recurso="${1}"
    local valor="${2}"
    local limiar="${3}"
    local mensagem="ALERTA: ${recurso} em ${valor} (limiar: ${limiar}) em $(hostname)"

    echo -e "${RED}${BOLD}${mensagem}${NC}"

    # Email (se configurado)
    if [[ -n "${ALERTA_EMAIL}" ]] && command -v mail &>/dev/null; then
        echo "${mensagem}" | mail -s "Alerta Sistema: ${recurso}" "${ALERTA_EMAIL}"
    fi

    # Slack (se configurado)
    if [[ -n "${ALERTA_SLACK}" ]] && command -v curl &>/dev/null; then
        curl -s -X POST "${ALERTA_SLACK}" \
            -H 'Content-type: application/json' \
            -d "{\"text\":\":warning: ${mensagem}\"}" &>/dev/null || true
    fi
}

# =============================================================================
# HEALTH CHECK COMPLETO
# =============================================================================

verificar_saude() {
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo ""
    echo -e "${BOLD}=== Monitor de Sistema — ${timestamp} ===${NC}"
    echo ""

    # CPU
    local cpu
    cpu=$(obter_cpu_percent)
    printf "  %-12s %s\n" "CPU:" "$(status_cor "${cpu}" "${LIMIAR_CPU}")"
    [[ "${cpu}" -ge "${LIMIAR_CPU}" ]] && enviar_alerta "CPU" "${cpu}%" "${LIMIAR_CPU}%"

    # Memória
    local mem
    mem=$(obter_memoria_percent)
    printf "  %-12s %s\n" "Memória:" "$(status_cor "${mem}" "${LIMIAR_MEM}")"
    [[ "${mem}" -ge "${LIMIAR_MEM}" ]] && enviar_alerta "Memória" "${mem}%" "${LIMIAR_MEM}%"

    # Disco
    local disco
    disco=$(obter_disco_percent "/")
    printf "  %-12s %s\n" "Disco (/):" "$(status_cor "${disco}" "${LIMIAR_DISCO}")"
    [[ "${disco}" -ge "${LIMIAR_DISCO}" ]] && enviar_alerta "Disco /" "${disco}%" "${LIMIAR_DISCO}%"

    # Load Average
    local load
    load=$(obter_load_average)
    local load_int
    load_int=$(echo "${load}" | cut -d. -f1)
    printf "  %-12s " "Load:"
    if [[ "${load_int}" -ge "${LIMIAR_LOAD}" ]]; then
        echo -e "${RED}${load}${NC}"
        enviar_alerta "Load Average" "${load}" "${LIMIAR_LOAD}"
    else
        echo -e "${GREEN}${load}${NC}"
    fi

    # Processos zumbi
    local zumbis
    zumbis=$(ps aux | awk '$8=="Z"' | wc -l)
    printf "  %-12s %s\n" "Zumbis:" "${zumbis}"

    echo ""
}

# =============================================================================
# EXECUÇÃO
# =============================================================================
main() {
    echo -e "${BOLD}Monitorador de Sistema${NC}"
    echo "Limiares: CPU=${LIMIAR_CPU}% MEM=${LIMIAR_MEM}% DISCO=${LIMIAR_DISCO}% LOAD=${LIMIAR_LOAD}"
    echo "Modo: ${MODO}"

    if [[ "${MODO}" == "continuo" ]]; then
        echo "Pressione Ctrl+C para parar"
        while true; do
            verificar_saude
            sleep "${INTERVALO}"
        done
    else
        verificar_saude
    fi
}

main "$@"

# =============================================================================
# USO
# =============================================================================
cat << 'EOF'

=== Uso ===
# One-shot (padrão):
bash 02-monitorador-sistema.sh

# Modo contínuo:
MODO=continuo bash 02-monitorador-sistema.sh

# Com limiares customizados:
LIMIAR_CPU=70 LIMIAR_MEM=80 MODO=continuo bash 02-monitorador-sistema.sh

# Via cron a cada 5 minutos:
*/5 * * * * ALERTA_EMAIL=admin@empresa.com /caminho/02-monitorador-sistema.sh
EOF
