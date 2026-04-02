#!/usr/bin/env bash
# =============================================================================
# Técnicas de Debugging em Bash
# Semana 9: Boas Práticas
# =============================================================================
# Conceito: Debugar scripts bash não precisa ser um mistério. bash possui
# flags nativas poderosas para rastrear execução, e padrões como dry-run
# e verbose mode tornam seus scripts muito mais depuráveis.
# =============================================================================

set -uo pipefail
# Nota: -e removido para permitir erros controlados na demonstração

# =============================================================================
# FLAGS DE DEBUG DO BASH
# =============================================================================
echo "=== Flags Nativas de Debug ==="
cat << 'EOF'
bash -n script.sh   → Verifica sintaxe SEM executar (parse only)
bash -x script.sh   → Executa com trace (mostra cada comando)
bash -v script.sh   → Verbose: mostra o script conforme é lido
bash -xv script.sh  → Combinação: trace + verbose

No script (aplicar a uma seção):
  set -x   → Liga trace
  set +x   → Desliga trace
  set -v   → Liga verbose
  set +v   → Desliga verbose
EOF

# =============================================================================
# TRACE COM PS4 PERSONALIZADO
# =============================================================================
echo ""
echo "=== PS4: Personalizando o trace ==="

# PS4 padrão é "+ " — pouco informativo
# Versão útil: mostra arquivo, linha e função

export PS4='+(${BASH_SOURCE}:${LINENO}): ${FUNCNAME[0]:+${FUNCNAME[0]}(): }'

# Demonstração de trace em uma seção
echo "--- Início do trace ---"
set -x
minha_funcao() {
    local x=10
    local y=20
    echo $((x + y))
}
resultado=$(minha_funcao)
set +x
echo "--- Fim do trace ---"
echo "Resultado: ${resultado}"

# =============================================================================
# TRAP DEBUG - INSPEÇÃO LINHA A LINHA
# =============================================================================
echo ""
echo "=== trap DEBUG: executa antes de cada comando ==="
cat << 'EOF'
# Adiciona inspeção linha a linha:
trap 'echo "Linha ${LINENO}: ${BASH_COMMAND}"' DEBUG

# Para remover depois:
trap - DEBUG

# Útil para descobrir exatamente onde um script trava
EOF

# =============================================================================
# INSPECIONAR VARIÁVEIS COM declare -p
# =============================================================================
echo ""
echo "=== declare -p: inspeciona variáveis ==="

# Mostra tipo E valor de uma variável
declare -a meu_array=("item1" "item2" "item3")
declare -A meu_mapa=([chave1]="valor1" [chave2]="valor2")
declare -i meu_inteiro=42

echo "Array simples:"
declare -p meu_array

echo ""
echo "Array associativo:"
declare -p meu_mapa

echo ""
echo "Inteiro:"
declare -p meu_inteiro

# =============================================================================
# MODO DRY-RUN
# =============================================================================
echo ""
echo "=== Dry-run Mode (simulação sem execução) ==="

# Convencão: DRY_RUN=true → só imprime, não executa
DRY_RUN="${DRY_RUN:-false}"

executar() {
    if [[ "${DRY_RUN}" == "true" ]]; then
        echo "[DRY-RUN] Simularia: $*"
        return 0
    fi

    echo "[EXEC] Executando: $*"
    "$@"
}

# Teste com dry-run desligado
executar echo "Comando real executado"

# Teste com dry-run ligado
DRY_RUN=true
executar echo "Isso não executa de verdade"
executar rm -rf /tmp/arquivo-inexistente
DRY_RUN=false

# =============================================================================
# VERBOSE MODE
# =============================================================================
echo ""
echo "=== Verbose Mode ==="

VERBOSE="${VERBOSE:-false}"

verbose() {
    [[ "${VERBOSE}" == "true" ]] && echo "[VERBOSE] $*" || true
}

processar() {
    verbose "Iniciando processamento com parâmetros: $*"
    verbose "PID: $$ | Data: $(date)"

    local resultado="processado"

    verbose "Resultado obtido: ${resultado}"
    echo "${resultado}"
}

# Sem verbose
processar "arquivo.txt"

# Com verbose
VERBOSE=true
processar "arquivo.txt"
VERBOSE=false

# =============================================================================
# BASH_SOURCE, LINENO, FUNCNAME
# =============================================================================
echo ""
echo "=== Variáveis especiais de debug ==="

mostrar_contexto() {
    echo "Arquivo:  ${BASH_SOURCE[0]}"
    echo "Linha:    ${LINENO}"
    echo "Função:   ${FUNCNAME[0]}"
    echo "Chamador: ${FUNCNAME[1]:-main}"
}

wrapper() {
    mostrar_contexto
}

wrapper

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Execute este script com: bash -x 03-debug.sh
   Observe o trace de cada comando
2. Mude PS4 para mostrar timestamp: '+($(date +%H:%M:%S) ${LINENO}): '
3. Adicione DRY_RUN=true ao início e execute um script de limpeza
   que apaga arquivos — o dry-run deve mostrar sem apagar
4. Use declare -p para inspecionar variáveis complexas em seu próximo script
5. Crie uma função debug_var() que chama declare -p em um nome de variável
EOF
