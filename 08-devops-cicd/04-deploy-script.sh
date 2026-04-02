#!/usr/bin/env bash
# =============================================================================
# Script de Deploy - Blue/Green Deployment
# Semana 8: CI/CD Scripting
# =============================================================================
# Conceito: Blue/Green Deployment mantém duas versões do app ao mesmo tempo.
# "Blue" é a versão atual (produção), "Green" é a nova. Após validar Green,
# o tráfego é direcionado para ela. Zero downtime e rollback instantâneo.
#
# Este padrão usa symlinks para troca atômica de versão.
# =============================================================================

set -euo pipefail

# =============================================================================
# CONFIGURAÇÃO
# =============================================================================
readonly APP_NAME="${APP_NAME:-minha-app}"
readonly DEPLOY_DIR="${DEPLOY_DIR:-/tmp/deployments}"
readonly RELEASES_DIR="${DEPLOY_DIR}/releases"
readonly CURRENT_LINK="${DEPLOY_DIR}/current"
readonly VERSION="${VERSION:-$(date +%Y%m%d_%H%M%S)}"
readonly MAX_RELEASES=5  # Mantém apenas as últimas N releases

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# =============================================================================
# FUNÇÕES DE LOG
# =============================================================================
log() { echo -e "${BLUE}[DEPLOY]${NC} $*"; }
ok()  { echo -e "${GREEN}[OK]${NC}    $*"; }
warn(){ echo -e "${YELLOW}[WARN]${NC}  $*"; }
erro(){ echo -e "${RED}[ERRO]${NC}  $*" >&2; }

# =============================================================================
# SETUP INICIAL
# =============================================================================
setup_estrutura() {
    log "Criando estrutura de diretórios..."
    mkdir -p "${RELEASES_DIR}"
    ok "Estrutura criada em: ${DEPLOY_DIR}"
}

# =============================================================================
# ETAPA 1: PREPARAR RELEASE
# =============================================================================
preparar_release() {
    local release_dir="${RELEASES_DIR}/${VERSION}"

    log "Preparando release: ${VERSION}"
    mkdir -p "${release_dir}"

    # Simula cópia de arquivos da aplicação
    # Em produção: rsync, docker pull, git clone, etc.
    echo "versao=${VERSION}" > "${release_dir}/config.txt"
    echo "app=${APP_NAME}"  >> "${release_dir}/config.txt"
    echo "data=$(date)"     >> "${release_dir}/config.txt"

    # Cria um script fake de app para simulação
    cat > "${release_dir}/app.sh" << APPEOF
#!/usr/bin/env bash
echo "App ${APP_NAME} v${VERSION} rodando!"
APPEOF
    chmod +x "${release_dir}/app.sh"

    ok "Release preparada em: ${release_dir}"
    echo "${release_dir}"
}

# =============================================================================
# ETAPA 2: HEALTH CHECK
# =============================================================================
health_check() {
    local release_dir="${1}"
    local tentativas="${2:-3}"

    log "Executando health check em: ${release_dir}"

    for ((i=1; i<=tentativas; i++)); do
        log "  Tentativa ${i}/${tentativas}..."

        # Simula health check (em produção: curl http://localhost:8080/health)
        if [[ -f "${release_dir}/app.sh" ]]; then
            ok "  Health check passou!"
            return 0
        fi

        warn "  Health check falhou, aguardando 2s..."
        sleep 2
    done

    erro "Health check falhou após ${tentativas} tentativas"
    return 1
}

# =============================================================================
# ETAPA 3: TROCA ATÔMICA (Blue → Green)
# =============================================================================
ativar_release() {
    local release_dir="${1}"
    local release_anterior=""

    # Salva a release anterior para possível rollback
    if [[ -L "${CURRENT_LINK}" ]]; then
        release_anterior=$(readlink "${CURRENT_LINK}")
        log "Release anterior: ${release_anterior}"
    fi

    log "Ativando nova release (troca atômica via symlink)..."

    # ln -sfn: troca ATÔMICA — sem downtime
    # -s: symbolic link
    # -f: força (substitui se existir)
    # -n: trata destino como arquivo, não diretório
    ln -sfn "${release_dir}" "${CURRENT_LINK}"

    ok "Release ativada! Symlink: ${CURRENT_LINK} → ${release_dir}"
    echo "${release_anterior}"
}

# =============================================================================
# ROLLBACK
# =============================================================================
rollback() {
    local release_anterior="${1:-}"

    if [[ -z "${release_anterior}" ]]; then
        erro "Sem release anterior para rollback"
        return 1
    fi

    if [[ ! -d "${release_anterior}" ]]; then
        erro "Release anterior não encontrada: ${release_anterior}"
        return 1
    fi

    warn "Executando ROLLBACK para: ${release_anterior}"
    ln -sfn "${release_anterior}" "${CURRENT_LINK}"
    ok "Rollback concluído!"
}

# =============================================================================
# LIMPEZA DE RELEASES ANTIGAS
# =============================================================================
limpar_releases_antigas() {
    log "Limpando releases antigas (mantendo ${MAX_RELEASES} mais recentes)..."

    local releases_para_remover
    releases_para_remover=$(
        ls -1t "${RELEASES_DIR}" | tail -n +$((MAX_RELEASES + 1))
    )

    if [[ -z "${releases_para_remover}" ]]; then
        ok "Nenhuma release antiga para remover"
        return 0
    fi

    while IFS= read -r release; do
        local dir="${RELEASES_DIR}/${release}"
        # Não remove a release atual
        if [[ "$(readlink "${CURRENT_LINK}" 2>/dev/null)" == "${dir}" ]]; then
            warn "  Mantendo (é a atual): ${dir}"
            continue
        fi
        rm -rf "${dir}"
        ok "  Removida: ${dir}"
    done <<< "${releases_para_remover}"
}

# =============================================================================
# PIPELINE COMPLETO DE DEPLOY
# =============================================================================
executar_deploy() {
    local release_anterior=""

    echo ""
    echo "========================================"
    echo "  DEPLOY: ${APP_NAME} v${VERSION}"
    echo "========================================"
    echo ""

    # Trap para rollback automático em caso de erro
    trap 'erro "Deploy FALHOU! Iniciando rollback..."; rollback "${release_anterior}" || true' ERR

    setup_estrutura

    local release_dir
    release_dir=$(preparar_release)

    if ! health_check "${release_dir}"; then
        erro "Health check falhou — abortando deploy"
        rm -rf "${release_dir}"
        exit 1
    fi

    release_anterior=$(ativar_release "${release_dir}")

    limpar_releases_antigas

    # Remove o trap de erro (deploy bem-sucedido)
    trap - ERR

    echo ""
    echo "========================================"
    ok "DEPLOY CONCLUÍDO COM SUCESSO!"
    echo "  App:     ${APP_NAME}"
    echo "  Versão:  ${VERSION}"
    echo "  Path:    ${CURRENT_LINK}"
    echo "========================================"
    echo ""

    # Mostra resultado
    log "Testando a versão ativa:"
    bash "${CURRENT_LINK}/app.sh"
}

# =============================================================================
# EXECUÇÃO
# =============================================================================
executar_deploy

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Execute o script múltiplas vezes e veja as releases sendo criadas
2. Observe o diretório /tmp/deployments/releases/
3. Verifique o symlink: ls -la /tmp/deployments/current
4. Modifique health_check para simular uma falha e veja o rollback automático
5. Adicione uma etapa de notificação (echo ou curl para um webhook Slack)
EOF
