#!/usr/bin/env bash
# =============================================================================
# Projeto 1: Backup Automático com Rotação
# Semana 10: Projetos Reais
# =============================================================================
# Projeto real: cria backups comprimidos de diretórios, verifica integridade,
# faz rotação automática (remove backups mais antigos que N dias) e loga
# tudo em arquivo de log. Pronto para uso com crontab.
# =============================================================================

set -euo pipefail

# =============================================================================
# CONFIGURAÇÃO
# =============================================================================
readonly SCRIPT_NAME="backup-automatico"
readonly BACKUP_BASE="${BACKUP_DIR:-/tmp/backups}"
readonly LOG_FILE="${BACKUP_BASE}/backup.log"
readonly RETENCAO_DIAS="${RETENCAO_DIAS:-7}"
readonly TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Cores
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

# =============================================================================
# LOGGING
# =============================================================================
mkdir -p "${BACKUP_BASE}"

log() {
    local nivel="${1}"; shift
    local msg="[$(date '+%Y-%m-%d %H:%M:%S')] [${nivel}] $*"

    case "${nivel}" in
        INFO)  echo -e "${GREEN}${msg}${NC}" ;;
        WARN)  echo -e "${YELLOW}${msg}${NC}" ;;
        ERROR) echo -e "${RED}${msg}${NC}" >&2 ;;
        *)     echo "${msg}" ;;
    esac

    echo "${msg}" >> "${LOG_FILE}"
}

# =============================================================================
# VERIFICAÇÃO DE ESPAÇO EM DISCO
# =============================================================================
verificar_espaco() {
    local destino="${1}"
    local minimo_mb="${2:-100}"

    local disponivel_kb
    disponivel_kb=$(df "${destino}" | awk 'NR==2 {print $4}')
    local disponivel_mb=$((disponivel_kb / 1024))

    if [[ ${disponivel_mb} -lt ${minimo_mb} ]]; then
        log "ERROR" "Espaço insuficiente: ${disponivel_mb}MB (mínimo: ${minimo_mb}MB)"
        return 1
    fi

    log "INFO" "Espaço disponível: ${disponivel_mb}MB"
}

# =============================================================================
# CRIAR BACKUP
# =============================================================================
criar_backup() {
    local origem="${1:?Informe o diretório de origem}"
    local nome="${2:-$(basename "${origem}")}"

    local arquivo_backup="${BACKUP_BASE}/${nome}_${TIMESTAMP}.tar.gz"

    log "INFO" "Iniciando backup: ${origem} → ${arquivo_backup}"

    if [[ ! -d "${origem}" ]]; then
        log "ERROR" "Diretório não existe: ${origem}"
        return 1
    fi

    # tar com exclusões comuns
    tar -czf "${arquivo_backup}" \
        --exclude="*.log" \
        --exclude="*.tmp" \
        --exclude=".git" \
        --exclude="node_modules" \
        --exclude="__pycache__" \
        -C "$(dirname "${origem}")" \
        "$(basename "${origem}")" 2>/dev/null || {
        log "ERROR" "Falha ao criar backup"
        rm -f "${arquivo_backup}"
        return 1
    }

    local tamanho
    tamanho=$(du -sh "${arquivo_backup}" | cut -f1)
    log "INFO" "Backup criado: ${arquivo_backup} (${tamanho})"

    echo "${arquivo_backup}"
}

# =============================================================================
# VERIFICAR INTEGRIDADE
# =============================================================================
verificar_integridade() {
    local arquivo="${1}"

    log "INFO" "Verificando integridade: ${arquivo}"

    if tar -tzf "${arquivo}" &>/dev/null; then
        log "INFO" "Integridade OK: ${arquivo}"
        return 0
    else
        log "ERROR" "Arquivo corrompido: ${arquivo}"
        return 1
    fi
}

# =============================================================================
# ROTAÇÃO: REMOVER BACKUPS ANTIGOS
# =============================================================================
rotacionar_backups() {
    local prefixo="${1}"

    log "INFO" "Rotação: removendo backups com mais de ${RETENCAO_DIAS} dias..."

    local removidos=0

    while IFS= read -r arquivo; do
        log "INFO" "  Removendo: ${arquivo}"
        rm -f "${arquivo}"
        ((removidos++))
    done < <(find "${BACKUP_BASE}" -name "${prefixo}_*.tar.gz" \
        -mtime "+${RETENCAO_DIAS}" 2>/dev/null)

    log "INFO" "Rotação concluída: ${removidos} arquivo(s) removido(s)"
}

# =============================================================================
# RELATÓRIO
# =============================================================================
gerar_relatorio() {
    local nome="${1}"

    echo ""
    echo "========================================"
    echo "  RELATÓRIO DE BACKUP"
    echo "========================================"

    local total
    total=$(find "${BACKUP_BASE}" -name "${nome}_*.tar.gz" 2>/dev/null | wc -l)

    echo "Backups existentes: ${total}"
    echo "Localização: ${BACKUP_BASE}"
    echo "Log: ${LOG_FILE}"
    echo ""
    echo "Últimos backups:"
    find "${BACKUP_BASE}" -name "${nome}_*.tar.gz" -printf "%T@ %p\n" 2>/dev/null | \
        sort -rn | head -5 | awk '{print "  " $2}'
    echo "========================================"
}

# =============================================================================
# EXECUÇÃO PRINCIPAL
# =============================================================================
main() {
    local origem="${1:-/tmp}"
    local nome="${2:-$(basename "${origem}")}"

    log "INFO" "=== Iniciando ${SCRIPT_NAME} ==="

    verificar_espaco "${BACKUP_BASE}" 50

    local arquivo
    arquivo=$(criar_backup "${origem}" "${nome}")

    verificar_integridade "${arquivo}"
    rotacionar_backups "${nome}"
    gerar_relatorio "${nome}"

    log "INFO" "=== Backup concluído com sucesso ==="
}

main "$@"

# =============================================================================
# USO COM CRONTAB
# =============================================================================
cat << 'EOF'

=== Configurar no crontab ===
crontab -e

# Backup diário às 2h da manhã:
0 2 * * * BACKUP_DIR=/var/backups /caminho/para/01-backup-automatico.sh /var/www/html webapp

# Backup a cada 6 horas com retenção de 30 dias:
0 */6 * * * BACKUP_DIR=/var/backups RETENCAO_DIAS=30 /caminho/01-backup-automatico.sh /etc configs
EOF
