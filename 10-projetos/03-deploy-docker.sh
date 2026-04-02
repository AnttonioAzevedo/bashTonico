#!/usr/bin/env bash
# =============================================================================
# Projeto 3: Deploy de Container Docker com Rollback
# Semana 10: Projetos Reais
# =============================================================================
# Projeto real: faz deploy de uma imagem Docker com zero downtime usando
# renomeação de containers, verifica saúde após deploy e faz rollback
# automático se o health check falhar.
# =============================================================================

set -euo pipefail

# =============================================================================
# CONFIGURAÇÃO
# =============================================================================
readonly APP_NAME="${APP_NAME:-minha-app}"
readonly IMAGE="${IMAGE:-nginx:alpine}"
readonly PORTA="${PORTA:-8080}"
readonly PORTA_INTERNA="${PORTA_INTERNA:-80}"
readonly REDE_DOCKER="${REDE_DOCKER:-app-network}"
readonly ENV_FILE="${ENV_FILE:-.env.producao}"
readonly HEALTH_URL="${HEALTH_URL:-http://localhost:${PORTA}/}"
readonly HEALTH_TIMEOUT="${HEALTH_TIMEOUT:-30}"  # segundos

# Nomes dos containers
readonly CONTAINER_ATIVO="${APP_NAME}-blue"
readonly CONTAINER_NOVO="${APP_NAME}-green"

# Cores
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

log()  { echo -e "${BLUE}[DEPLOY]${NC} $*"; }
ok()   { echo -e "${GREEN}[OK]${NC}    $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC}  $*"; }
erro() { echo -e "${RED}[ERRO]${NC}  $*" >&2; }

# =============================================================================
# VERIFICAÇÕES INICIAIS
# =============================================================================
verificar_docker() {
    if ! command -v docker &>/dev/null; then
        erro "Docker não instalado"
        exit 1
    fi

    if ! docker info &>/dev/null; then
        erro "Docker daemon não está rodando"
        exit 1
    fi

    ok "Docker disponível"
}

# =============================================================================
# GARANTIR REDE DOCKER
# =============================================================================
garantir_rede() {
    if ! docker network inspect "${REDE_DOCKER}" &>/dev/null; then
        log "Criando rede Docker: ${REDE_DOCKER}"
        docker network create "${REDE_DOCKER}"
        ok "Rede criada"
    else
        ok "Rede já existe: ${REDE_DOCKER}"
    fi
}

# =============================================================================
# BAIXAR NOVA IMAGEM
# =============================================================================
baixar_imagem() {
    log "Baixando imagem: ${IMAGE}"
    docker pull "${IMAGE}"
    ok "Imagem atualizada: ${IMAGE}"
}

# =============================================================================
# INICIAR NOVO CONTAINER (GREEN)
# =============================================================================
iniciar_green() {
    # Remove container green anterior se existir
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NOVO}$"; then
        warn "Removendo container green anterior..."
        docker rm -f "${CONTAINER_NOVO}"
    fi

    log "Iniciando novo container: ${CONTAINER_NOVO}"

    local args=(
        "run" "-d"
        "--name" "${CONTAINER_NOVO}"
        "--network" "${REDE_DOCKER}"
        "-p" "${PORTA}:${PORTA_INTERNA}"
        "--restart" "unless-stopped"
    )

    # Adiciona env file se existir
    if [[ -f "${ENV_FILE}" ]]; then
        args+=("--env-file" "${ENV_FILE}")
        log "Usando env file: ${ENV_FILE}"
    fi

    args+=("${IMAGE}")

    docker "${args[@]}"
    ok "Container green iniciado: ${CONTAINER_NOVO}"
}

# =============================================================================
# HEALTH CHECK
# =============================================================================
aguardar_saude() {
    log "Aguardando health check em ${HEALTH_URL} (timeout: ${HEALTH_TIMEOUT}s)..."

    local inicio
    inicio=$(date +%s)

    while true; do
        local agora
        agora=$(date +%s)
        local decorrido=$((agora - inicio))

        if [[ ${decorrido} -ge ${HEALTH_TIMEOUT} ]]; then
            erro "Health check timeout após ${HEALTH_TIMEOUT}s"
            return 1
        fi

        if curl -sf --max-time 3 "${HEALTH_URL}" &>/dev/null; then
            ok "Health check passou! (${decorrido}s)"
            return 0
        fi

        log "  Aguardando... (${decorrido}s/${HEALTH_TIMEOUT}s)"
        sleep 2
    done
}

# =============================================================================
# TROCA BLUE → GREEN (zero downtime)
# =============================================================================
trocar_blue_green() {
    log "Trocando containers: blue → green"

    # Remove o blue atual se existir
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_ATIVO}$"; then
        log "Parando container blue: ${CONTAINER_ATIVO}"
        docker stop "${CONTAINER_ATIVO}" --time 30 || true
        docker rm "${CONTAINER_ATIVO}" || true
    fi

    # Renomeia green para blue
    docker rename "${CONTAINER_NOVO}" "${CONTAINER_ATIVO}"
    ok "Container ativo: ${CONTAINER_ATIVO}"
}

# =============================================================================
# ROLLBACK
# =============================================================================
rollback() {
    erro "=== ROLLBACK ATIVADO ==="

    # Para e remove o container green com problema
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NOVO}$"; then
        warn "Removendo container green com problema: ${CONTAINER_NOVO}"
        docker stop "${CONTAINER_NOVO}" --time 5 &>/dev/null || true
        docker rm "${CONTAINER_NOVO}" &>/dev/null || true
    fi

    # Verifica se blue ainda está rodando
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_ATIVO}$"; then
        ok "Container blue ainda ativo — sem interrupção de serviço"
    else
        erro "Container blue não está rodando — serviço pode estar indisponível"
    fi
}

# =============================================================================
# PIPELINE COMPLETO
# =============================================================================
main() {
    echo ""
    echo "========================================"
    echo "  DEPLOY: ${APP_NAME}"
    echo "  Imagem: ${IMAGE}"
    echo "  Porta:  ${PORTA}"
    echo "========================================"
    echo ""

    # Rollback automático em caso de qualquer erro
    trap 'rollback' ERR

    verificar_docker
    garantir_rede
    baixar_imagem
    iniciar_green

    if ! aguardar_saude; then
        rollback
        exit 1
    fi

    trocar_blue_green

    # Remove trap de erro (sucesso)
    trap - ERR

    echo ""
    echo "========================================"
    ok "DEPLOY CONCLUÍDO!"
    echo "  Container: ${CONTAINER_ATIVO}"
    echo "  URL: ${HEALTH_URL}"
    echo "========================================"

    echo ""
    log "Status final:"
    docker ps --filter "name=${APP_NAME}" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

main "$@"
