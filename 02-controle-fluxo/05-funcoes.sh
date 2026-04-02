#!/usr/bin/env bash
# =============================================================
# 05 - Funções
# Objetivo: organizar código em blocos reutilizáveis
# =============================================================

# --- Definição de função ---
# Duas sintaxes equivalentes:
function saudar {
    echo "Olá, $1!"
}

despedir() {
    echo "Até logo, $1!"
}

saudar "Tony"
despedir "Tony"

echo ""
echo "=== Funções com múltiplos parâmetros ==="
function info_servidor {
    local HOST="$1"
    local PORTA="$2"
    local AMBIENTE="${3:-dev}"  # valor padrão se não informado

    echo "Host: $HOST | Porta: $PORTA | Ambiente: $AMBIENTE"
}

info_servidor "api.exemplo.com" "443" "prod"
info_servidor "db.local" "5432"  # AMBIENTE usa padrão "dev"

echo ""
echo "=== Return values ==="
# bash functions não retornam strings — usam echo para isso
# return só retorna códigos numéricos (0-255)

function soma {
    local RESULTADO=$(($1 + $2))
    echo "$RESULTADO"  # "retorno" via echo
}

function eh_par {
    local N=$1
    [ $((N % 2)) -eq 0 ]  # return implícito: 0 (true) ou 1 (false)
}

TOTAL=$(soma 15 27)
echo "Soma: $TOTAL"

eh_par 4 && echo "4 é par" || echo "4 é ímpar"
eh_par 7 && echo "7 é par" || echo "7 é ímpar"

echo ""
echo "=== local: escopo de variáveis ==="
GLOBAL="global"

function testar_escopo {
    local LOCAL="só dentro da função"
    GLOBAL="modificado pela função"  # modifica a global!
    echo "Dentro: LOCAL=$LOCAL, GLOBAL=$GLOBAL"
}

echo "Antes: GLOBAL=$GLOBAL"
testar_escopo
echo "Depois: GLOBAL=$GLOBAL"
# echo "LOCAL=$LOCAL"  # → vazio (fora do escopo)

echo ""
echo "=== Funções de logging (padrão DevOps) ==="
# Padrão muito usado em scripts profissionais
function log_info  { echo "[INFO]  $(date '+%H:%M:%S') $*"; }
function log_warn  { echo "[WARN]  $(date '+%H:%M:%S') $*" >&2; }
function log_error { echo "[ERROR] $(date '+%H:%M:%S') $*" >&2; }

log_info  "Iniciando deploy..."
log_warn  "Variável TIMEOUT não definida, usando padrão"
log_error "Falha ao conectar no banco de dados"

# EXERCÍCIO:
# Crie uma função chamada verificar_porta que recebe host e porta.
# Ela deve usar nc -z para checar se a porta está aberta.
# Retorne 0 se aberta, 1 se fechada, e imprima uma mensagem descritiva.
