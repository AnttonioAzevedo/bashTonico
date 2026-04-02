#!/usr/bin/env bash
# =============================================================================
# Testes Automatizados para Scripts Bash
# Semana 8: CI/CD Scripting
# =============================================================================
# Conceito: Scripts bash também precisam de testes! BATS (Bash Automated
# Testing System) é o framework padrão. Este arquivo mostra como criar um
# framework básico próprio e como usar BATS.
# =============================================================================

set -euo pipefail

# =============================================================================
# FRAMEWORK DE TESTES BÁSICO
# =============================================================================

# Contadores globais
TESTES_TOTAL=0
TESTES_PASSOU=0
TESTES_FALHOU=0

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Asserção: valores iguais
assert_igual() {
    local descricao="${1}"
    local esperado="${2}"
    local recebido="${3}"

    ((TESTES_TOTAL++))

    if [[ "${esperado}" == "${recebido}" ]]; then
        echo -e "${GREEN}  PASSOU${NC}: ${descricao}"
        ((TESTES_PASSOU++))
    else
        echo -e "${RED}  FALHOU${NC}: ${descricao}"
        echo "         Esperado: '${esperado}'"
        echo "         Recebido: '${recebido}'"
        ((TESTES_FALHOU++))
    fi
}

# Asserção: código de saída
assert_exit_code() {
    local descricao="${1}"
    local codigo_esperado="${2}"
    shift 2
    local comando=("$@")

    ((TESTES_TOTAL++))

    local codigo_real=0
    "${comando[@]}" &>/dev/null || codigo_real=$?

    if [[ "${codigo_esperado}" -eq "${codigo_real}" ]]; then
        echo -e "${GREEN}  PASSOU${NC}: ${descricao}"
        ((TESTES_PASSOU++))
    else
        echo -e "${RED}  FALHOU${NC}: ${descricao}"
        echo "         Código esperado: ${codigo_esperado}"
        echo "         Código recebido: ${codigo_real}"
        ((TESTES_FALHOU++))
    fi
}

# Asserção: saída contém texto
assert_contem() {
    local descricao="${1}"
    local texto="${2}"
    local saida="${3}"

    ((TESTES_TOTAL++))

    if echo "${saida}" | grep -q "${texto}"; then
        echo -e "${GREEN}  PASSOU${NC}: ${descricao}"
        ((TESTES_PASSOU++))
    else
        echo -e "${RED}  FALHOU${NC}: ${descricao}"
        echo "         Esperava conter: '${texto}'"
        ((TESTES_FALHOU++))
    fi
}

# Resumo final dos testes
resumo_testes() {
    echo ""
    echo "========================================"
    echo "RESUMO DOS TESTES"
    echo "========================================"
    echo "Total:   ${TESTES_TOTAL}"
    echo -e "Passou:  ${GREEN}${TESTES_PASSOU}${NC}"
    echo -e "Falhou:  ${RED}${TESTES_FALHOU}${NC}"

    if [[ ${TESTES_FALHOU} -eq 0 ]]; then
        echo -e "\n${GREEN}TODOS OS TESTES PASSARAM!${NC}"
        return 0
    else
        echo -e "\n${RED}${TESTES_FALHOU} TESTE(S) FALHARAM!${NC}"
        return 1
    fi
}

# =============================================================================
# FUNÇÕES A TESTAR
# =============================================================================

# Formata bytes em formato legível
formatar_bytes() {
    local bytes="${1}"

    if [[ "${bytes}" -lt 1024 ]]; then
        echo "${bytes}B"
    elif [[ "${bytes}" -lt $((1024 * 1024)) ]]; then
        echo "$((bytes / 1024))KB"
    elif [[ "${bytes}" -lt $((1024 * 1024 * 1024)) ]]; then
        echo "$((bytes / 1024 / 1024))MB"
    else
        echo "$((bytes / 1024 / 1024 / 1024))GB"
    fi
}

# Valida um endereço IP
validar_ip() {
    local ip="${1}"
    local regex='^([0-9]{1,3}\.){3}[0-9]{1,3}$'

    if [[ ! "${ip}" =~ ${regex} ]]; then
        return 1
    fi

    # Valida cada octeto
    IFS='.' read -r -a octetos <<< "${ip}"
    for octeto in "${octetos[@]}"; do
        if [[ "${octeto}" -gt 255 ]]; then
            return 1
        fi
    done

    return 0
}

# Conta palavras em uma string
contar_palavras() {
    echo "${1}" | wc -w | tr -d ' '
}

# =============================================================================
# SUITE DE TESTES
# =============================================================================

echo "========================================"
echo "  EXECUTANDO TESTES AUTOMATIZADOS"
echo "========================================"

echo ""
echo "--- Testes: formatar_bytes ---"
assert_igual "512 bytes"     "512B"  "$(formatar_bytes 512)"
assert_igual "1 kilobyte"    "1KB"   "$(formatar_bytes 1024)"
assert_igual "1 megabyte"    "1MB"   "$(formatar_bytes 1048576)"
assert_igual "1 gigabyte"    "1GB"   "$(formatar_bytes 1073741824)"

echo ""
echo "--- Testes: validar_ip ---"
assert_exit_code "IP válido: 192.168.1.1"   0 validar_ip "192.168.1.1"
assert_exit_code "IP válido: 10.0.0.1"      0 validar_ip "10.0.0.1"
assert_exit_code "IP inválido: 256.0.0.1"   1 validar_ip "256.0.0.1"
assert_exit_code "IP inválido: texto"        1 validar_ip "nao-e-ip"
assert_exit_code "IP inválido: vazio"        1 validar_ip ""

echo ""
echo "--- Testes: contar_palavras ---"
assert_igual "Uma palavra"     "1" "$(contar_palavras "hello")"
assert_igual "Três palavras"   "3" "$(contar_palavras "um dois tres")"
assert_igual "String vazia"    "0" "$(contar_palavras "")"

resumo_testes

# =============================================================================
# BATS - Bash Automated Testing System
# =============================================================================
echo ""
echo "=== BATS (Framework profissional) ==="
cat << 'EOF'
# Instalação:
# npm install -g bats  ou  brew install bats-core

# Exemplo de arquivo test.bats:
#!/usr/bin/env bats

@test "formatar_bytes: 1024 = 1KB" {
    source ./minhas-funcoes.sh
    resultado=$(formatar_bytes 1024)
    [ "${resultado}" = "1KB" ]
}

@test "validar_ip: IP válido" {
    source ./minhas-funcoes.sh
    run validar_ip "192.168.1.1"
    [ "${status}" -eq 0 ]
}

@test "script existe e é executável" {
    [ -x "./meu-script.sh" ]
}

# Executar: bats test.bats
# Saída:
#   ✓ formatar_bytes: 1024 = 1KB
#   ✓ validar_ip: IP válido
#   ✓ script existe e é executável
#   3 tests, 0 failures
EOF

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Execute os testes acima e observe o relatório
2. Modifique formatar_bytes para retornar resultado errado e veja o teste falhar
3. Adicione uma função validar_porta(porta) que valida portas 1-65535
4. Escreva 3 testes para essa nova função usando assert_igual e assert_exit_code
5. (Avançado) Instale BATS e converta os testes para o formato .bats
EOF
