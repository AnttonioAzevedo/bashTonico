#!/usr/bin/env bash
# =============================================================================
# Projeto 5: Pipeline CI Local
# Semana 10: Projetos Reais
# =============================================================================
# Projeto final: simula um pipeline de CI completo localmente. Verifica
# estrutura do repositório, valida todos os scripts, executa testes,
# verifica segurança e gera relatório. Use antes de cada push!
# =============================================================================

set -euo pipefail

# =============================================================================
# CONFIGURAÇÃO
# =============================================================================
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$(dirname "${SCRIPT_DIR}")"
readonly CI_START=$(date +%s)
readonly RELATORIO="/tmp/ci-relatorio-$(date +%Y%m%d_%H%M%S).txt"

# Cores e formatação
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; BOLD='\033[1m'; NC='\033[0m'

# Contadores
ETAPAS_PASSOU=0
ETAPAS_FALHOU=0
ETAPAS_AVISO=0

# =============================================================================
# HELPERS DE OUTPUT
# =============================================================================
passou()  { echo -e "  ${GREEN}PASSOU${NC}  $*"; ((ETAPAS_PASSOU++)); }
falhou()  { echo -e "  ${RED}FALHOU${NC}  $*"; ((ETAPAS_FALHOU++)); }
aviso()   { echo -e "  ${YELLOW}AVISO${NC}   $*"; ((ETAPAS_AVISO++)); }
titulo()  { echo -e "\n${BOLD}${BLUE}▶ $*${NC}"; }
separador(){ printf '%s\n' "$(printf '─%.0s' {1..50})"; }

log_relatorio() { echo "$*" >> "${RELATORIO}"; }

# =============================================================================
# ETAPA 1: ESTRUTURA DO REPOSITÓRIO
# =============================================================================
verificar_estrutura() {
    titulo "Etapa 1: Estrutura do Repositório"
    separador

    local modulos=(
        "01-fundamentos"
        "02-controle-fluxo"
        "03-io-texto"
        "04-sistema"
        "05-devops-linux"
        "06-devops-docker"
        "07-devops-cloud"
        "08-devops-cicd"
        "09-boas-praticas"
        "10-projetos"
    )

    local arquivos_obrigatorios=(
        "README.md"
        "CLAUDE.md"
        "ex.log"
    )

    for modulo in "${modulos[@]}"; do
        if [[ -d "${PROJECT_ROOT}/${modulo}" ]]; then
            local count
            count=$(find "${PROJECT_ROOT}/${modulo}" -name "*.sh" | wc -l)
            passou "Módulo ${modulo}/ (${count} scripts)"
        else
            falhou "Módulo ausente: ${modulo}/"
        fi
    done

    for arquivo in "${arquivos_obrigatorios[@]}"; do
        if [[ -f "${PROJECT_ROOT}/${arquivo}" ]]; then
            passou "Arquivo obrigatório: ${arquivo}"
        else
            aviso "Arquivo esperado: ${arquivo}"
        fi
    done
}

# =============================================================================
# ETAPA 2: INVENTÁRIO DE SCRIPTS
# =============================================================================
inventariar_scripts() {
    titulo "Etapa 2: Inventário de Scripts"
    separador

    local total
    total=$(find "${PROJECT_ROOT}" -name "*.sh" -not -path "*/.git/*" | wc -l)

    passou "Total de scripts: ${total}"
    log_relatorio "Scripts encontrados: ${total}"

    echo "  Distribuição por módulo:"
    for modulo in "${PROJECT_ROOT}"/*/; do
        local nome
        nome=$(basename "${modulo}")
        local count
        count=$(find "${modulo}" -name "*.sh" 2>/dev/null | wc -l)
        if [[ ${count} -gt 0 ]]; then
            printf "    %-25s %d scripts\n" "${nome}" "${count}"
        fi
    done
}

# =============================================================================
# ETAPA 3: VERIFICAÇÃO DE SINTAXE
# =============================================================================
verificar_sintaxe() {
    titulo "Etapa 3: Sintaxe Bash"
    separador

    local erros=0
    local ok_count=0

    while IFS= read -r script; do
        if bash -n "${script}" 2>/dev/null; then
            ((ok_count++))
        else
            falhou "Erro de sintaxe: ${script#${PROJECT_ROOT}/}"
            ((erros++))
        fi
    done < <(find "${PROJECT_ROOT}" -name "*.sh" -not -path "*/.git/*")

    if [[ ${erros} -eq 0 ]]; then
        passou "Todos os ${ok_count} scripts com sintaxe válida"
    fi

    log_relatorio "Sintaxe: ${ok_count} OK, ${erros} erros"
}

# =============================================================================
# ETAPA 4: SHELLCHECK
# =============================================================================
verificar_shellcheck() {
    titulo "Etapa 4: ShellCheck (análise estática)"
    separador

    if ! command -v shellcheck &>/dev/null; then
        aviso "shellcheck não instalado — instale: apt install shellcheck"
        return
    fi

    local avisos=0
    local ok_count=0

    while IFS= read -r script; do
        if shellcheck -S warning "${script}" 2>/dev/null; then
            ((ok_count++))
        else
            aviso "Aviso shellcheck: ${script#${PROJECT_ROOT}/}"
            ((avisos++))
        fi
    done < <(find "${PROJECT_ROOT}" -name "*.sh" -not -path "*/.git/*")

    if [[ ${avisos} -eq 0 ]]; then
        passou "ShellCheck: sem avisos em ${ok_count} scripts"
    else
        aviso "ShellCheck: ${avisos} script(s) com avisos"
    fi
}

# =============================================================================
# ETAPA 5: PERMISSÕES
# =============================================================================
verificar_permissoes() {
    titulo "Etapa 5: Permissões de Execução"
    separador

    local sem_permissao=0
    local com_permissao=0

    while IFS= read -r script; do
        if [[ -x "${script}" ]]; then
            ((com_permissao++))
        else
            aviso "Sem permissão: ${script#${PROJECT_ROOT}/}"
            ((sem_permissao++))
        fi
    done < <(find "${PROJECT_ROOT}" -name "*.sh" -not -path "*/.git/*")

    if [[ ${sem_permissao} -eq 0 ]]; then
        passou "Todos os ${com_permissao} scripts são executáveis"
    else
        aviso "${sem_permissao} script(s) sem permissão (chmod +x)"
    fi
}

# =============================================================================
# ETAPA 6: SHEBANG
# =============================================================================
verificar_shebang() {
    titulo "Etapa 6: Shebang (#!/usr/bin/env bash)"
    separador

    local sem_shebang=0
    local com_shebang=0

    while IFS= read -r script; do
        local primeira_linha
        primeira_linha=$(head -1 "${script}")

        if [[ "${primeira_linha}" =~ ^#!.*bash ]]; then
            ((com_shebang++))
        else
            aviso "Sem shebang bash: ${script#${PROJECT_ROOT}/}"
            ((sem_shebang++))
        fi
    done < <(find "${PROJECT_ROOT}" -name "*.sh" -not -path "*/.git/*")

    if [[ ${sem_shebang} -eq 0 ]]; then
        passou "Todos os ${com_shebang} scripts com shebang correto"
    else
        aviso "${sem_shebang} script(s) sem shebang bash"
    fi
}

# =============================================================================
# ETAPA 7: VERIFICAR EX.LOG
# =============================================================================
verificar_exlog() {
    titulo "Etapa 7: Arquivo ex.log"
    separador

    local exlog="${PROJECT_ROOT}/ex.log"

    if [[ ! -f "${exlog}" ]]; then
        falhou "ex.log não encontrado!"
        return
    fi

    local linhas
    linhas=$(wc -l < "${exlog}")
    passou "ex.log existe (${linhas} linhas)"

    # Verifica se tem conteúdo de log real
    if grep -qi "error\|warn\|info\|debug" "${exlog}" 2>/dev/null; then
        passou "ex.log contém entradas de log reconhecíveis"
    else
        aviso "ex.log pode não ter formato de log padrão"
    fi
}

# =============================================================================
# RELATÓRIO FINAL
# =============================================================================
relatorio_final() {
    local ci_end
    ci_end=$(date +%s)
    local duracao=$((ci_end - CI_START))

    echo ""
    separador
    echo -e "${BOLD}RESULTADO DA PIPELINE CI${NC}"
    separador
    printf "  %-15s %d\n" "Passou:" "${ETAPAS_PASSOU}"
    printf "  %-15s %d\n" "Avisos:" "${ETAPAS_AVISO}"
    printf "  %-15s %d\n" "Falhou:" "${ETAPAS_FALHOU}"
    printf "  %-15s %ds\n" "Duração:" "${duracao}"
    separador

    {
        echo "CI Pipeline - $(date)"
        echo "Passou: ${ETAPAS_PASSOU} | Avisos: ${ETAPAS_AVISO} | Falhou: ${ETAPAS_FALHOU}"
        echo "Duração: ${duracao}s"
    } >> "${RELATORIO}"

    echo "Relatório: ${RELATORIO}"

    if [[ ${ETAPAS_FALHOU} -eq 0 ]]; then
        echo -e "\n${GREEN}${BOLD}PIPELINE CI: PASSOU!${NC}"
        return 0
    else
        echo -e "\n${RED}${BOLD}PIPELINE CI: FALHOU (${ETAPAS_FALHOU} erro(s))${NC}"
        return 1
    fi
}

# =============================================================================
# EXECUÇÃO
# =============================================================================
echo -e "${BOLD}========================================"
echo "      PIPELINE CI LOCAL"
echo "      Projeto: Bash DevOps"
echo -e "========================================${NC}"
echo "Raiz: ${PROJECT_ROOT}"
echo "Relatório: ${RELATORIO}"

verificar_estrutura
inventariar_scripts
verificar_sintaxe
verificar_shellcheck
verificar_permissoes
verificar_shebang
verificar_exlog
relatorio_final
