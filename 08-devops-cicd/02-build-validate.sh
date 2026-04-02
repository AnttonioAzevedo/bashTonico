#!/usr/bin/env bash
# =============================================================================
# Build e Validação de Pipeline
# Semana 8: CI/CD Scripting
# =============================================================================
# Conceito: Pipelines de CI/CD executam etapas sequenciais de build,
# validação e testes. Este script demonstra como estruturar uma pipeline
# local com etapas claras, logs e tratamento de falhas.
# =============================================================================

set -euo pipefail

# =============================================================================
# CONFIGURAÇÃO DA PIPELINE
# =============================================================================
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$(dirname "${SCRIPT_DIR}")"
readonly LOG_FILE="/tmp/build-$(date +%Y%m%d_%H%M%S).log"
readonly BUILD_START=$(date +%s)

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# =============================================================================
# FUNÇÕES DE LOG
# =============================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $*" | tee -a "${LOG_FILE}"
}

log_ok() {
    echo -e "${GREEN}[OK]${NC}   $*" | tee -a "${LOG_FILE}"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $*" | tee -a "${LOG_FILE}"
}

log_erro() {
    echo -e "${RED}[ERRO]${NC} $*" | tee -a "${LOG_FILE}"
}

# =============================================================================
# ETAPAS DA PIPELINE
# =============================================================================

# Etapa 1: Verificar dependências
etapa_dependencias() {
    log_info "Etapa 1/5: Verificando dependências..."

    local dependencias=("bash" "find" "grep" "awk")
    local opcionais=("shellcheck" "docker" "aws")
    local faltando=()

    for dep in "${dependencias[@]}"; do
        if command -v "${dep}" &>/dev/null; then
            log_ok "  ${dep} encontrado"
        else
            faltando+=("${dep}")
            log_erro "  ${dep} NÃO encontrado"
        fi
    done

    for dep in "${opcionais[@]}"; do
        if command -v "${dep}" &>/dev/null; then
            log_ok "  ${dep} encontrado (opcional)"
        else
            log_warn "  ${dep} não encontrado (opcional)"
        fi
    done

    if [[ ${#faltando[@]} -gt 0 ]]; then
        log_erro "Dependências obrigatórias faltando: ${faltando[*]}"
        return 1
    fi

    log_ok "Etapa 1 concluída"
}

# Etapa 2: Validar sintaxe de scripts
etapa_sintaxe() {
    log_info "Etapa 2/5: Validando sintaxe bash..."

    local erros=0
    local total=0

    while IFS= read -r script; do
        ((total++))
        if bash -n "${script}" 2>/dev/null; then
            log_ok "  OK: ${script}"
        else
            log_erro "  FALHA: ${script}"
            ((erros++))
        fi
    done < <(find "${PROJECT_ROOT}" -name "*.sh" -not -path "*/.git/*")

    log_info "  Total: ${total} scripts | Erros: ${erros}"

    if [[ ${erros} -gt 0 ]]; then
        log_erro "Etapa 2 FALHOU: ${erros} script(s) com erro de sintaxe"
        return 1
    fi

    log_ok "Etapa 2 concluída"
}

# Etapa 3: ShellCheck (análise estática)
etapa_shellcheck() {
    log_info "Etapa 3/5: ShellCheck (análise estática)..."

    if ! command -v shellcheck &>/dev/null; then
        log_warn "shellcheck não instalado — etapa ignorada"
        log_warn "Instale: apt install shellcheck  ou  brew install shellcheck"
        return 0
    fi

    local erros=0

    while IFS= read -r script; do
        if shellcheck -S warning "${script}" 2>/dev/null; then
            log_ok "  OK: ${script}"
        else
            log_warn "  AVISO em: ${script} (não bloqueia pipeline)"
            ((erros++)) || true
        fi
    done < <(find "${PROJECT_ROOT}" -name "*.sh" -not -path "*/.git/*")

    log_ok "Etapa 3 concluída (${erros} avisos)"
}

# Etapa 4: Verificar permissões
etapa_permissoes() {
    log_info "Etapa 4/5: Verificando permissões..."

    local sem_permissao=0

    while IFS= read -r script; do
        if [[ -x "${script}" ]]; then
            log_ok "  Executável: ${script}"
        else
            log_warn "  Sem permissão: ${script} (execute: chmod +x ${script})"
            ((sem_permissao++)) || true
        fi
    done < <(find "${PROJECT_ROOT}" -name "*.sh" -not -path "*/.git/*")

    if [[ ${sem_permissao} -gt 0 ]]; then
        log_warn "${sem_permissao} script(s) sem permissão de execução"
    fi

    log_ok "Etapa 4 concluída"
}

# Etapa 5: Relatório final
etapa_relatorio() {
    log_info "Etapa 5/5: Gerando relatório..."

    local build_end
    build_end=$(date +%s)
    local duracao=$((build_end - BUILD_START))

    echo ""
    echo "========================================"
    log_ok "PIPELINE CONCLUÍDA com sucesso!"
    echo "  Duração: ${duracao}s"
    echo "  Log:     ${LOG_FILE}"
    echo "========================================"
}

# =============================================================================
# EXECUÇÃO DA PIPELINE
# =============================================================================
echo "========================================"
echo "    PIPELINE DE BUILD E VALIDAÇÃO"
echo "========================================"
echo "Projeto: ${PROJECT_ROOT}"
echo "Log:     ${LOG_FILE}"
echo ""

etapa_dependencias
etapa_sintaxe
etapa_shellcheck
etapa_permissoes
etapa_relatorio

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Execute este script no repositório: bash 02-build-validate.sh
2. Crie um script com erro de sintaxe e veja a etapa 2 falhar
3. Adicione uma etapa 6 que conte quantas linhas de código existem
4. Integre no GitHub Actions: crie .github/workflows/ci.yml chamando este script
EOF
