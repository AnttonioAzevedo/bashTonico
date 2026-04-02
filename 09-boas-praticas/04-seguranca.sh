#!/usr/bin/env bash
# =============================================================================
# Segurança em Scripts Bash
# Semana 9: Boas Práticas
# =============================================================================
# Conceito: Scripts bash podem ser vetores de ataque se escritos de forma
# descuidada. Command injection, path traversal, e exposição de credenciais
# são vulnerabilidades comuns. Este script mostra os padrões seguros.
# =============================================================================

set -euo pipefail

# =============================================================================
# COMMAND INJECTION - O PERIGO MAIS COMUM
# =============================================================================
echo "=== Command Injection ==="

# PERIGOSO: concatenação direta em eval ou backticks
nome_usuario="usuario; rm -rf /tmp/alvo"

echo "Exemplo de input malicioso: '${nome_usuario}'"

# ERRADO (vulnerável):
# resultado=$(eval "id ${nome_usuario}")  # rm -rf seria executado!

# CORRETO: passar como argumento, não interpretar como shell
buscar_usuario_seguro() {
    local usuario="${1}"

    # Valida antes: apenas alfanumérico e hífen
    if [[ ! "${usuario}" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        echo "ERRO: Nome de usuário inválido: '${usuario}'"
        return 1
    fi

    # id recebe o argumento como dado, não como comando
    id "${usuario}" 2>/dev/null || echo "Usuário não encontrado: ${usuario}"
}

buscar_usuario_seguro "root"
buscar_usuario_seguro "usuario; rm -rf /tmp" || true

# =============================================================================
# ASPAS - PROTEÇÃO CONTRA WORD SPLITTING
# =============================================================================
echo ""
echo "=== Aspas: Sempre cite variáveis ==="

arquivo_com_espacos="/tmp/meu arquivo com espacos.txt"

# Demonstração do problema
echo "Variável: ${arquivo_com_espacos}"

# ERRADO: sem aspas, bash interpreta espaços como separadores de argumentos
# ls $arquivo_com_espacos  → tenta: ls /tmp/meu arquivo com espacos.txt (4 args!)

# CORRETO: sempre com aspas duplas
# ls "${arquivo_com_espacos}"  → um argumento correto

echo "Regra: SEMPRE use \"\${variavel}\" — nunca \$variavel sozinho"

# =============================================================================
# VALIDAÇÃO DE ENTRADA
# =============================================================================
echo ""
echo "=== Validação de Entrada ==="

# Valida número de porta (1-65535)
validar_porta() {
    local porta="${1}"

    # É número?
    if [[ ! "${porta}" =~ ^[0-9]+$ ]]; then
        echo "ERRO: Porta inválida (não numérica): '${porta}'"
        return 1
    fi

    # Está no range?
    if [[ "${porta}" -lt 1 || "${porta}" -gt 65535 ]]; then
        echo "ERRO: Porta fora do range (1-65535): ${porta}"
        return 1
    fi

    echo "Porta válida: ${porta}"
}

# Valida hostname (letras, números, hífen, ponto)
validar_hostname() {
    local host="${1}"
    local regex='^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$'

    if [[ ! "${host}" =~ ${regex} ]]; then
        echo "ERRO: Hostname inválido: '${host}'"
        return 1
    fi

    echo "Hostname válido: ${host}"
}

validar_porta "8080"
validar_porta "99999" || true
validar_porta "abc"   || true

validar_hostname "meu-servidor.exemplo.com"
validar_hostname "servidor../../../etc/passwd" || true

# =============================================================================
# ARQUIVOS TEMPORÁRIOS SEGUROS
# =============================================================================
echo ""
echo "=== Arquivos Temporários Seguros ==="

# ERRADO: nome previsível → race condition e symlink attacks
# TEMP=/tmp/meu-script.tmp
# echo "dados" > $TEMP

# CORRETO: mktemp cria arquivo com nome único e imprevisível
TEMP_DIR=$(mktemp -d)
TEMP_FILE=$(mktemp "${TEMP_DIR}/processo.XXXXXX")

# Garante limpeza sempre (mesmo em erro)
trap 'rm -rf "${TEMP_DIR}"' EXIT

echo "Diretório temporário seguro: ${TEMP_DIR}"
echo "Arquivo temporário: ${TEMP_FILE}"

# Define permissão restrita imediatamente
chmod 600 "${TEMP_FILE}"
echo "dados sensíveis" > "${TEMP_FILE}"
echo "Permissões do arquivo:"
ls -la "${TEMP_FILE}"

# =============================================================================
# EVITAR EXECUÇÃO COMO ROOT
# =============================================================================
echo ""
echo "=== Verificação de Privilégios ==="

verificar_nao_root() {
    if [[ "${EUID}" -eq 0 ]]; then
        echo "AVISO: Este script não deve ser executado como root!"
        echo "Execute como usuário normal."
        return 1
    fi
    echo "OK: Executando como usuário não-root (UID: ${EUID})"
}

verificar_nao_root || true

# Quando root for necessário, use sudo para comandos específicos
echo "Padrão correto: sudo apenas onde necessário"
echo "  # ERRADO: sudo bash meu-script.sh (script inteiro como root)"
echo "  # CORRETO: sudo systemctl restart nginx (só o comando necessário)"

# =============================================================================
# CHECKLIST DE SEGURANÇA
# =============================================================================
echo ""
echo "=== Checklist de Segurança para Deploy ==="
cat << 'EOF'
Antes de executar scripts em produção, verifique:

[ ] set -euo pipefail está presente
[ ] Todas as variáveis estão entre aspas duplas "${var}"
[ ] Entradas do usuário são validadas com regex
[ ] Nenhuma credencial hardcoded (use env vars)
[ ] Arquivos temporários criados com mktemp
[ ] trap EXIT para limpeza garantida
[ ] Script não executa como root desnecessariamente
[ ] eval e backticks com variáveis externas evitados
[ ] .env não está no repositório (.gitignore)
[ ] Permissões de arquivo verificadas (chmod 600 para secrets)
EOF

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Tente "injetar" um comando na função buscar_usuario_seguro:
   buscar_usuario_seguro "root; echo INJETADO"
   Observe que a validação bloqueia

2. Crie uma função validar_email() usando regex
3. Escreva um script que usa mktemp para processar dados e limpa ao sair
4. Identifique 3 vulnerabilidades em scripts anteriores deste curso
5. Revise um script que você escreveu e aplique o checklist acima
EOF
