#!/usr/bin/env bash
# =============================================================================
# Variáveis de Ambiente e Secrets
# Semana 7: Cloud com AWS
# =============================================================================
# Conceito: NUNCA hardcode credenciais em código. Use variáveis de ambiente,
# AWS Secrets Manager ou SSM Parameter Store. Scripts seguros são essenciais
# para DevOps profissional.
# =============================================================================

set -euo pipefail

# =============================================================================
# CARREGANDO .env
# =============================================================================
echo "=== Carregando arquivo .env ==="

# Função para carregar variáveis de um arquivo .env
carregar_env() {
    local arquivo="${1:-.env}"

    if [[ ! -f "${arquivo}" ]]; then
        echo "AVISO: Arquivo ${arquivo} não encontrado"
        return 1
    fi

    echo "Carregando: ${arquivo}"

    # Lê linha por linha, ignora comentários e linhas vazias
    while IFS= read -r linha; do
        # Ignora comentários (#) e linhas vazias
        [[ "${linha}" =~ ^[[:space:]]*# ]] && continue
        [[ -z "${linha}" ]] && continue

        # Exporta a variável
        export "${linha?}"
    done < "${arquivo}"

    echo "Variáveis carregadas de ${arquivo}"
}

# Cria um .env de exemplo para demonstração
cat > /tmp/demo.env << 'EOF'
# Configurações da aplicação
DB_HOST=localhost
DB_PORT=5432
DB_NAME=minha_app
# DB_PASSWORD=senha_super_secreta  ← NUNCA commite isto!
APP_ENV=staging
LOG_LEVEL=info
EOF

carregar_env /tmp/demo.env
echo "DB_HOST carregado: ${DB_HOST:-não definido}"

# =============================================================================
# VALIDAÇÃO DE VARIÁVEIS OBRIGATÓRIAS
# =============================================================================
echo ""
echo "=== Validação de Variáveis Obrigatórias ==="

# Valida que todas as variáveis obrigatórias estão definidas
validar_variaveis() {
    local variaveis=("$@")
    local faltando=()

    for var in "${variaveis[@]}"; do
        if [[ -z "${!var:-}" ]]; then
            faltando+=("${var}")
        fi
    done

    if [[ ${#faltando[@]} -gt 0 ]]; then
        echo "ERRO: Variáveis obrigatórias não definidas:"
        printf '  - %s\n' "${faltando[@]}"
        return 1
    fi

    echo "Todas as variáveis obrigatórias estão definidas."
    return 0
}

# Teste: DB_HOST foi carregado, mas DB_PASSWORD não
export DB_HOST="${DB_HOST:-localhost}"
validar_variaveis "DB_HOST" "DB_PORT" "DB_PASSWORD" || true

# =============================================================================
# AWS SECRETS MANAGER
# =============================================================================
echo ""
echo "=== AWS Secrets Manager ==="

cat << 'EOF'
# Criar um secret:
# aws secretsmanager create-secret \
#   --name "/producao/app/db-password" \
#   --secret-string "minha_senha_super_segura"

# Ler um secret:
# aws secretsmanager get-secret-value \
#   --secret-id "/producao/app/db-password" \
#   --query 'SecretString' \
#   --output text

# Ler e exportar como variável:
# export DB_PASSWORD=$(
#   aws secretsmanager get-secret-value \
#     --secret-id "/producao/app/db-password" \
#     --query 'SecretString' \
#     --output text
# )
EOF

# Função para ler um secret do Secrets Manager
ler_secret() {
    local nome="${1:?Informe o nome do secret}"

    # aws secretsmanager get-secret-value \
    #   --secret-id "${nome}" \
    #   --query 'SecretString' \
    #   --output text 2>/dev/null

    echo "valor_secreto_simulado (secret: ${nome})"
}

# =============================================================================
# AWS SSM PARAMETER STORE
# =============================================================================
echo ""
echo "=== SSM Parameter Store ==="

cat << 'EOF'
# Criar parâmetro (texto simples):
# aws ssm put-parameter \
#   --name "/app/staging/db-host" \
#   --value "db.staging.example.com" \
#   --type String

# Criar parâmetro criptografado (SecureString):
# aws ssm put-parameter \
#   --name "/app/staging/db-password" \
#   --value "senha_secreta" \
#   --type SecureString

# Ler parâmetro com descriptografia:
# aws ssm get-parameter \
#   --name "/app/staging/db-password" \
#   --with-decryption \
#   --query 'Parameter.Value' \
#   --output text
EOF

# Função para ler parâmetro do SSM
ler_parametro_ssm() {
    local nome="${1:?Informe o nome do parâmetro}"
    local descriptografar="${2:-true}"

    local args=("--name" "${nome}" "--query" "Parameter.Value" "--output" "text")

    if [[ "${descriptografar}" == "true" ]]; then
        args+=("--with-decryption")
    fi

    # aws ssm get-parameter "${args[@]}" 2>/dev/null
    echo "valor_parametro_simulado (param: ${nome})"
}

# Carrega múltiplos parâmetros de um path SSM
carregar_ssm_path() {
    local path="${1:?Informe o path}"

    echo "Carregando parâmetros de ${path}..."

    # aws ssm get-parameters-by-path \
    #   --path "${path}" \
    #   --with-decryption \
    #   --query 'Parameters[*].[Name,Value]' \
    #   --output text | while IFS=$'\t' read -r nome valor; do
    #     # Extrai só a última parte do nome (/app/prod/DB_HOST -> DB_HOST)
    #     var_nome=$(basename "${nome}")
    #     export "${var_nome}=${valor}"
    #     echo "  Exportado: ${var_nome}"
    # done

    echo "(simulação - descomente para usar de verdade)"
}

# =============================================================================
# BOAS PRÁTICAS DE SEGURANÇA
# =============================================================================
echo ""
echo "=== Boas Práticas de Segurança ==="
cat << 'EOF'
1. NUNCA commite .env ou arquivos com credenciais
   → Adicione ao .gitignore: .env, *.key, *.pem, credentials

2. Use IAM Roles em vez de Access Keys quando possível
   → EC2, Lambda, ECS assumem roles automaticamente

3. Rotacione credenciais regularmente
   → aws iam rotate-access-key

4. Use o princípio do menor privilégio
   → Dê apenas as permissões necessárias

5. Auditoria com CloudTrail
   → aws cloudtrail lookup-events --lookup-attributes ...

6. Nunca logue credenciais
   → set +x  antes de operações com secrets
EOF

# =============================================================================
# EXECUÇÃO DAS FUNÇÕES
# =============================================================================
echo ""
echo "=== Demonstração ==="
ler_secret "/producao/app/db-password"
ler_parametro_ssm "/app/staging/api-key"
carregar_ssm_path "/app/producao/"

# Limpeza
rm -f /tmp/demo.env

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Crie um arquivo .env local com variáveis fictícias
2. Use a função carregar_env para importar as variáveis
3. Use validar_variaveis para verificar que todas estão presentes
4. (Com AWS) Crie um secret no Secrets Manager e leia via script
5. Adicione .env ao seu .gitignore do projeto
EOF
