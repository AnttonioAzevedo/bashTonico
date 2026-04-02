#!/usr/bin/env bash
# =============================================================================
# Tratamento de Erros Profissional
# Semana 9: Boas Práticas
# =============================================================================
# Conceito: Scripts bash falham silenciosamente por padrão. Em produção isso
# é catastrófico. As flags set -euo pipefail e os traps transformam seu
# script de "talvez funcione" para "falha de forma segura e previsível".
# =============================================================================

set -euo pipefail
# set -e  → Exit imediato em qualquer erro
# set -u  → Erro em variáveis não definidas
# set -o pipefail → Erro em pipes (ls | head falha se ls falhar)

# =============================================================================
# POR QUE set -euo pipefail É ESSENCIAL
# =============================================================================
echo "=== Por que usar set -euo pipefail ==="
cat << 'EOF'
Sem essas flags (comportamento padrão perigoso):
  cat arquivo_inexistente.txt  # Retorna erro, mas script CONTINUA
  echo ${VARIAVEL_NULA}        # Expande para vazio silenciosamente
  false | true                 # Retorna 0 (false ignorado no pipe!)

Com set -euo pipefail:
  → Script PARA imediatamente no primeiro erro
  → Variáveis não definidas causam erro explícito
  → Erros em pipes são propagados corretamente
EOF

# =============================================================================
# TRAP - CAPTURANDO SINAIS E EVENTOS
# =============================================================================
echo ""
echo "=== Trap: capturando eventos ==="

# Arquivo temporário para demonstração
TEMP_FILE=$(mktemp)

# trap EXIT: sempre executado ao sair (limpeza garantida)
cleanup() {
    echo "[CLEANUP] Removendo arquivos temporários..."
    rm -f "${TEMP_FILE}"
    echo "[CLEANUP] Limpeza concluída"
}
trap cleanup EXIT

# trap ERR: executado quando qualquer comando falha
trap_erro() {
    local codigo=$?
    local linha="${BASH_LINENO[0]}"
    echo ""
    echo "[ERRO] Comando falhou com código ${codigo} na linha ${linha}"
    echo "[ERRO] Script: ${BASH_SOURCE[0]}"
    echo "[ERRO] Função: ${FUNCNAME[1]:-main}"
}
trap trap_erro ERR

echo "Arquivo temporário criado: ${TEMP_FILE}"
echo "(será removido automaticamente ao sair via trap EXIT)"

# =============================================================================
# VERIFICAÇÃO EXPLÍCITA DE ERROS
# =============================================================================
echo ""
echo "=== Verificação Explícita ==="

# Método 1: || (OR) para erros inline
verificar_arquivo() {
    local arquivo="${1}"

    [[ -f "${arquivo}" ]] || {
        echo "ERRO: Arquivo não encontrado: ${arquivo}"
        return 1
    }

    echo "Arquivo OK: ${arquivo}"
}

# Método 2: if explícito (mais legível para lógica complexa)
verificar_dependencia() {
    local cmd="${1}"

    if ! command -v "${cmd}" &>/dev/null; then
        echo "ERRO: ${cmd} não está instalado"
        echo "Instale com: apt install ${cmd}  ou  brew install ${cmd}"
        return 1
    fi

    echo "Dependência OK: ${cmd}"
}

verificar_arquivo "/etc/hostname" || true
verificar_arquivo "/arquivo/inexistente" || true
verificar_dependencia "bash"
verificar_dependencia "ferramenta_inventada" || true

# =============================================================================
# VALIDAÇÃO DE ARGUMENTOS
# =============================================================================
echo ""
echo "=== Validação de Argumentos ==="

processar_arquivo() {
    local arquivo="${1:?ERRO: Informe o caminho do arquivo}"
    local modo="${2:-leitura}"  # Padrão: leitura

    # :? → erro se vazio ou não definido (com mensagem customizada)
    # :- → usa valor padrão se vazio ou não definido

    [[ -f "${arquivo}" ]] || {
        echo "ERRO: '${arquivo}' não é um arquivo válido"
        return 1
    }

    echo "Processando '${arquivo}' em modo: ${modo}"
}

processar_arquivo "/etc/hostname"
processar_arquivo "/etc/hostname" "escrita"
# processar_arquivo  # Descomentar para ver o erro de argumento obrigatório

# =============================================================================
# FILE LOCK - EVITAR EXECUÇÕES CONCORRENTES
# =============================================================================
echo ""
echo "=== File Lock (evitar execuções simultâneas) ==="

LOCK_FILE="/tmp/meu-script.lock"

adquirir_lock() {
    if [[ -f "${LOCK_FILE}" ]]; then
        local pid
        pid=$(cat "${LOCK_FILE}" 2>/dev/null || echo "")

        if [[ -n "${pid}" ]] && kill -0 "${pid}" 2>/dev/null; then
            echo "ERRO: Script já está rodando (PID: ${pid})"
            return 1
        fi

        echo "Lock órfão encontrado, removendo..."
        rm -f "${LOCK_FILE}"
    fi

    echo $$ > "${LOCK_FILE}"
    trap 'rm -f "${LOCK_FILE}"' EXIT
    echo "Lock adquirido (PID: $$)"
}

adquirir_lock

# =============================================================================
# RETRY COM BACKOFF EXPONENCIAL
# =============================================================================
echo ""
echo "=== Retry com Backoff Exponencial ==="

# Tenta um comando N vezes com espera crescente entre tentativas
retry() {
    local tentativas="${1}"
    local delay="${2}"
    shift 2
    local comando=("$@")

    for ((i=1; i<=tentativas; i++)); do
        echo "  Tentativa ${i}/${tentativas}: ${comando[*]}"

        if "${comando[@]}"; then
            echo "  Sucesso na tentativa ${i}!"
            return 0
        fi

        if [[ ${i} -lt ${tentativas} ]]; then
            echo "  Falhou, aguardando ${delay}s..."
            sleep "${delay}"
            delay=$((delay * 2))  # Backoff exponencial
        fi
    done

    echo "  ERRO: Todas as ${tentativas} tentativas falharam"
    return 1
}

# Simula um comando que falha nas primeiras vezes
contador=0
comando_instavel() {
    ((contador++))
    [[ ${contador} -ge 3 ]]  # Sucede na 3ª tentativa
}

retry 5 1 comando_instavel || true
rm -f "${LOCK_FILE}"

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Remova o set -euo pipefail e adicione um comando que falha
   Observe que o script continua mesmo com o erro
2. Restaure o set -euo pipefail e veja o comportamento correto
3. Crie uma função com :? para argumento obrigatório
4. Implemente um script de backup que usa trap EXIT para limpeza
5. Use a função retry para tentar uma conexão de rede
EOF
