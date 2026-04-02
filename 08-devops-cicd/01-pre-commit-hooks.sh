#!/usr/bin/env bash
# =============================================================================
# Git Hooks - Pre-commit e Validações
# Semana 8: CI/CD Scripting
# =============================================================================
# Conceito: Git hooks são scripts executados automaticamente em eventos Git.
# Pre-commit hooks rodam ANTES de cada commit, garantindo qualidade do código
# localmente — antes de chegar no CI/CD pipeline.
#
# Localização: .git/hooks/pre-commit (por projeto)
# Global:      ~/.config/git/hooks/ (todos os projetos)
# =============================================================================

set -euo pipefail

# =============================================================================
# ESTRUTURA DE HOOKS
# =============================================================================
echo "=== Hooks Git Disponíveis ==="
cat << 'EOF'
Hooks mais importantes para DevOps:

pre-commit      → Roda antes do commit (lint, testes, formatação)
commit-msg      → Valida a mensagem do commit (ex: Conventional Commits)
pre-push        → Roda antes do push (testes mais pesados)
post-merge      → Roda após merge (instalar dependências novas)
post-checkout   → Roda após checkout (setup de ambiente)
EOF

# =============================================================================
# INSTALANDO UM PRE-COMMIT HOOK
# =============================================================================
echo ""
echo "=== Instalando Pre-commit Hook ==="

instalar_hook_precommit() {
    local hook_file=".git/hooks/pre-commit"

    if [[ ! -d ".git" ]]; then
        echo "ERRO: Não é um repositório Git"
        return 1
    fi

    cat > "${hook_file}" << 'HOOK'
#!/usr/bin/env bash
# Hook pre-commit gerado automaticamente

set -euo pipefail

echo "=== Executando verificações pre-commit ==="

# 1. Verificar sintaxe de scripts bash
verificar_bash() {
    local arquivos
    arquivos=$(git diff --cached --name-only --diff-filter=ACM | grep '\.sh$' || true)

    if [[ -z "${arquivos}" ]]; then
        return 0
    fi

    echo "Verificando sintaxe bash..."
    while IFS= read -r arquivo; do
        bash -n "${arquivo}" || {
            echo "ERRO de sintaxe em: ${arquivo}"
            exit 1
        }
    done <<< "${arquivos}"

    echo "  ✓ Sintaxe bash OK"
}

# 2. ShellCheck (analisador estático para bash)
verificar_shellcheck() {
    if ! command -v shellcheck &>/dev/null; then
        echo "  AVISO: shellcheck não instalado (pule: brew install shellcheck)"
        return 0
    fi

    local arquivos
    arquivos=$(git diff --cached --name-only --diff-filter=ACM | grep '\.sh$' || true)

    [[ -z "${arquivos}" ]] && return 0

    echo "Executando shellcheck..."
    while IFS= read -r arquivo; do
        shellcheck "${arquivo}" || exit 1
    done <<< "${arquivos}"

    echo "  ✓ ShellCheck OK"
}

# 3. Detectar credenciais acidentais
detectar_credenciais() {
    echo "Verificando credenciais..."

    local padroes=(
        'AWS_SECRET_ACCESS_KEY\s*=\s*[A-Za-z0-9/+=]{40}'
        'password\s*=\s*["\x27][^"\x27]{8,}'
        'BEGIN (RSA|EC|OPENSSH) PRIVATE KEY'
        'api[_-]?key\s*=\s*["\x27][A-Za-z0-9]{20,}'
    )

    for padrao in "${padroes[@]}"; do
        if git diff --cached | grep -qiE "${padrao}"; then
            echo "ERRO: Possível credencial detectada no commit!"
            echo "Padrão encontrado: ${padrao}"
            echo "Use: git secrets ou trufflehog para auditoria completa"
            exit 1
        fi
    done

    echo "  ✓ Nenhuma credencial detectada"
}

# 4. Bloquear commit de arquivo .env
bloquear_env() {
    if git diff --cached --name-only | grep -q '\.env$'; then
        echo "ERRO: Tentativa de commitar arquivo .env!"
        echo "Adicione .env ao .gitignore"
        exit 1
    fi
    echo "  ✓ Nenhum .env no commit"
}

# Executa todas as verificações
verificar_bash
verificar_shellcheck
detectar_credenciais
bloquear_env

echo "=== Todas as verificações passaram! ==="
HOOK

    chmod +x "${hook_file}"
    echo "Hook instalado em: ${hook_file}"
}

# =============================================================================
# HOOK COMMIT-MSG (Conventional Commits)
# =============================================================================
echo ""
echo "=== Hook commit-msg (Conventional Commits) ==="

cat << 'EOF'
# Instalar em .git/hooks/commit-msg:
#!/usr/bin/env bash
# Valida formato: tipo(escopo): descrição
# Exemplos válidos:
#   feat: adiciona suporte a S3
#   fix(auth): corrige token expirado
#   docs: atualiza README

MSG=$(cat "$1")
PATTERN="^(feat|fix|docs|style|refactor|test|chore|perf|ci|revert)(\(.+\))?: .{1,100}$"

if ! echo "${MSG}" | grep -qE "${PATTERN}"; then
    echo "ERRO: Mensagem de commit inválida!"
    echo "Formato: tipo(escopo): descrição"
    echo "Tipos: feat, fix, docs, style, refactor, test, chore, perf, ci"
    exit 1
fi
EOF

# =============================================================================
# PRE-COMMIT FRAMEWORK
# =============================================================================
echo ""
echo "=== Framework pre-commit (recomendado para times) ==="

cat << 'EOF'
# Instalar: pip install pre-commit
# Criar .pre-commit-config.yaml:

repos:
  - repo: https://github.com/shellcheck-py/shellcheck-py
    rev: v0.9.0.6
    hooks:
      - id: shellcheck

  - repo: https://github.com/Yelp/detect-secrets
    rev: v1.4.0
    hooks:
      - id: detect-secrets

  - repo: https://github.com/commitizen-tools/commitizen
    rev: v3.12.0
    hooks:
      - id: commitizen

# Instalar os hooks: pre-commit install
# Rodar manualmente: pre-commit run --all-files
EOF

# =============================================================================
# EXECUÇÃO
# =============================================================================
echo ""
echo "=== Instalação do hook ==="
# instalar_hook_precommit  # Descomente em um repositório Git real

echo "(descomente instalar_hook_precommit para instalar em um repo real)"

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Em um repositório Git, instale o hook pre-commit com instalar_hook_precommit
2. Tente commitar um script .sh com erro de sintaxe e observe o bloqueio
3. Tente commitar um arquivo .env e observe o bloqueio
4. Instale shellcheck: brew install shellcheck  ou  apt install shellcheck
5. Configure o hook commit-msg para validar Conventional Commits
EOF
