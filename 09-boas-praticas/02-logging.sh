#!/usr/bin/env bash
# =============================================================================
# Sistema de Logging Profissional
# Semana 9: Boas Práticas
# =============================================================================
# Conceito: Logs são essenciais para diagnóstico em produção. Um bom sistema
# de logging tem: níveis (DEBUG/INFO/WARN/ERROR), timestamps, contexto,
# e suporte a formatos estruturados (JSON) para ferramentas como ELK/Datadog.
# =============================================================================

set -euo pipefail

# =============================================================================
# CONFIGURAÇÃO DO LOGGER
# =============================================================================

# Nível mínimo de log (DEBUG=0, INFO=1, WARN=2, ERROR=3)
LOG_LEVEL="${LOG_LEVEL:-1}"  # Padrão: INFO
LOG_FILE="${LOG_FILE:-}"     # Vazio = apenas stdout
LOG_FORMAT="${LOG_FORMAT:-text}"  # text ou json

# Códigos de cor ANSI
readonly COR_DEBUG='\033[0;36m'   # Ciano
readonly COR_INFO='\033[0;32m'    # Verde
readonly COR_WARN='\033[1;33m'    # Amarelo
readonly COR_ERROR='\033[0;31m'   # Vermelho
readonly COR_RESET='\033[0m'

# Mapeamento nível → número
nivel_para_numero() {
    case "${1^^}" in
        DEBUG) echo 0 ;;
        INFO)  echo 1 ;;
        WARN)  echo 2 ;;
        ERROR) echo 3 ;;
        *)     echo 1 ;;
    esac
}

# =============================================================================
# FUNÇÃO PRINCIPAL DE LOG
# =============================================================================

_log() {
    local nivel="${1}"
    shift
    local mensagem="$*"

    # Verifica se deve logar esse nível
    local nivel_num
    nivel_num=$(nivel_para_numero "${nivel}")

    if [[ ${nivel_num} -lt ${LOG_LEVEL} ]]; then
        return 0
    fi

    local timestamp
    timestamp=$(date '+%Y-%m-%dT%H:%M:%S')

    local funcao="${FUNCNAME[2]:-main}"
    local linha="${BASH_LINENO[1]}"

    if [[ "${LOG_FORMAT}" == "json" ]]; then
        # Formato JSON para Elasticsearch/Datadog/Splunk
        printf '{"timestamp":"%s","level":"%s","function":"%s","line":%s,"message":"%s"}\n' \
            "${timestamp}" "${nivel}" "${funcao}" "${linha}" "${mensagem}"
    else
        # Formato legível para humanos
        local cor
        case "${nivel}" in
            DEBUG) cor="${COR_DEBUG}" ;;
            INFO)  cor="${COR_INFO}"  ;;
            WARN)  cor="${COR_WARN}"  ;;
            ERROR) cor="${COR_ERROR}" ;;
            *)     cor="${COR_RESET}" ;;
        esac

        # Cor apenas se for terminal (não em arquivo/pipe)
        if [[ -t 1 ]]; then
            printf "${cor}[%s] [%-5s] [%s:%s]${COR_RESET} %s\n" \
                "${timestamp}" "${nivel}" "${funcao}" "${linha}" "${mensagem}"
        else
            printf "[%s] [%-5s] [%s:%s] %s\n" \
                "${timestamp}" "${nivel}" "${funcao}" "${linha}" "${mensagem}"
        fi
    fi | tee -a "${LOG_FILE:-/dev/null}" >&1
}

# API pública do logger
log_debug() { _log "DEBUG" "$@"; }
log_info()  { _log "INFO"  "$@"; }
log_warn()  { _log "WARN"  "$@"; }
log_error() { _log "ERROR" "$@"; }

# =============================================================================
# LOG COM DURAÇÃO DE ETAPAS
# =============================================================================

# Registra início e fim de uma etapa com duração
log_etapa() {
    local nome="${1}"
    shift
    local comando=("$@")

    log_info "Iniciando: ${nome}"
    local inicio
    inicio=$(date +%s%N)

    if "${comando[@]}"; then
        local fim
        fim=$(date +%s%N)
        local duracao_ms=$(( (fim - inicio) / 1000000 ))
        log_info "Concluído: ${nome} (${duracao_ms}ms)"
        return 0
    else
        log_error "Falhou: ${nome}"
        return 1
    fi
}

# =============================================================================
# DEMONSTRAÇÃO
# =============================================================================
echo "=== Logger em formato TEXT (padrão) ==="
LOG_LEVEL=0  # DEBUG = mostra tudo

log_debug "Variável X=42, Y=100"
log_info  "Aplicação iniciada com sucesso"
log_warn  "Memória em 85% — considere escalar"
log_error "Conexão com banco de dados recusada"

echo ""
echo "=== Logger em formato JSON ==="
LOG_FORMAT=json

log_info  "Serviço iniciado na porta 8080"
log_warn  "Timeout na requisição para /api/users"
log_error "Falha ao conectar em redis:6379"

echo ""
echo "=== Log com filtro de nível (INFO+) ==="
LOG_FORMAT=text
LOG_LEVEL=1  # Ignora DEBUG

log_debug "Este debug NÃO aparece (nível abaixo do mínimo)"
log_info  "Este INFO aparece"
log_warn  "Este WARN aparece"
log_error "Este ERROR aparece"

echo ""
echo "=== Log com duração de etapa ==="
simular_operacao() {
    sleep 0.1
    echo "operação executada"
}
log_etapa "Sincronizar dados" simular_operacao

# =============================================================================
# LOG PARA ARQUIVO
# =============================================================================
echo ""
echo "=== Log para arquivo ==="
LOG_FILE="/tmp/app-$(date +%Y%m%d).log"
LOG_FORMAT=text
LOG_LEVEL=1

log_info "Este log vai para stdout E para ${LOG_FILE}"
log_warn "Aviso importante registrado"

echo "Conteúdo do arquivo de log:"
cat "${LOG_FILE}"
rm -f "${LOG_FILE}"

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Mude LOG_LEVEL para 2 (WARN) e observe que DEBUG e INFO desaparecem
2. Mude LOG_FORMAT para json e veja a saída estruturada
3. Use log_etapa para medir o tempo de uma operação (ex: find)
4. Adicione um nível FATAL (acima de ERROR) que chama exit 1
5. Configure LOG_FILE e verifique o arquivo gerado
EOF
