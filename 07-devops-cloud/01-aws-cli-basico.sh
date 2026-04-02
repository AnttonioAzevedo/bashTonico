#!/usr/bin/env bash
# =============================================================================
# AWS CLI - Básico
# Semana 7: Cloud com AWS
# =============================================================================
# Conceito: O AWS CLI é a ferramenta de linha de comando para interagir com
# todos os serviços da Amazon Web Services. Dominá-lo é essencial para
# automação em cloud.
#
# Instalação: pip install awscli  ou  brew install awscli
# Configuração: aws configure  (pede: Access Key, Secret Key, Region, Format)
# =============================================================================

set -euo pipefail

# =============================================================================
# VERIFICAÇÃO DE DEPENDÊNCIAS
# =============================================================================
if ! command -v aws &>/dev/null; then
    echo "ERRO: AWS CLI não instalado."
    echo "Instale com: pip install awscli  ou  brew install awscli"
    exit 1
fi

# =============================================================================
# IDENTIDADE E CONTEXTO
# =============================================================================
echo "=== Identidade AWS ==="
# Mostra qual usuário/role está sendo usado
# aws sts get-caller-identity

echo "# Saída esperada:"
echo '# {
#     "UserId": "AIDACKCEVSQ6C2EXAMPLE",
#     "Account": "123456789012",
#     "Arn": "arn:aws:iam::123456789012:user/meu-usuario"
# }'

# =============================================================================
# FORMATAÇÃO DE SAÍDA
# =============================================================================
echo ""
echo "=== Formatos de Saída ==="

echo "# Formato padrão (JSON):"
echo "# aws ec2 describe-regions"
echo ""
echo "# Formato table (legível):"
echo "# aws ec2 describe-regions --output table"
echo ""
echo "# Formato text (para scripts):"
echo "# aws ec2 describe-regions --output text"
echo ""
echo "# Query com JMESPath (filtrar campos específicos):"
echo "# aws ec2 describe-regions --query 'Regions[].RegionName' --output text"

# =============================================================================
# FUNÇÕES UTILITÁRIAS
# =============================================================================

# Retorna a região configurada atualmente
obter_regiao() {
    aws configure get region 2>/dev/null || echo "us-east-1"
}

# Retorna o ID da conta AWS
obter_conta() {
    aws sts get-caller-identity --query 'Account' --output text 2>/dev/null || echo "N/A"
}

# Verifica se AWS CLI está configurado
verificar_configuracao() {
    local regiao
    regiao=$(aws configure get region 2>/dev/null)

    if [[ -z "${regiao}" ]]; then
        echo "AVISO: AWS CLI não configurado. Execute: aws configure"
        return 1
    fi

    echo "Região configurada: ${regiao}"
    return 0
}

# Lista regiões disponíveis
listar_regioes() {
    echo "=== Regiões AWS disponíveis ==="
    # aws ec2 describe-regions --query 'Regions[].RegionName' --output table
    echo "# (descomentado retorna regiões reais)"
    echo "Exemplo de regiões:"
    echo "  us-east-1 (N. Virginia)"
    echo "  us-west-2 (Oregon)"
    echo "  sa-east-1 (São Paulo)"
    echo "  eu-west-1 (Irlanda)"
}

# =============================================================================
# PERFIS (PROFILES)
# =============================================================================
echo ""
echo "=== Múltiplos Perfis ==="

echo "# Configurar perfil adicional:"
echo "# aws configure --profile producao"
echo ""
echo "# Usar perfil específico:"
echo "# aws s3 ls --profile producao"
echo ""
echo "# Definir perfil padrão via variável de ambiente:"
echo "# export AWS_PROFILE=producao"
echo ""
echo "# Credenciais temporárias (MFA/Assume Role):"
echo "# aws sts assume-role --role-arn arn:aws:iam::123:role/MinhaRole \\"
echo "#   --role-session-name minha-sessao"

# =============================================================================
# VARIÁVEIS DE AMBIENTE
# =============================================================================
echo ""
echo "=== Variáveis de Ambiente AWS ==="
cat << 'EOF'
# Substituem a configuração do arquivo ~/.aws/credentials:
# export AWS_ACCESS_KEY_ID=AKIA...
# export AWS_SECRET_ACCESS_KEY=...
# export AWS_DEFAULT_REGION=sa-east-1
# export AWS_PROFILE=staging

# IMPORTANTE em CI/CD: nunca hardcode credenciais!
# Use: variáveis de ambiente no pipeline
# Use: IAM Roles (EC2, ECS, Lambda assumem roles automaticamente)
EOF

# =============================================================================
# JQ - PROCESSAMENTO DE JSON
# =============================================================================
echo ""
echo "=== jq: processa JSON da AWS CLI ==="

echo "# Listar IDs de todas instâncias EC2:"
echo "# aws ec2 describe-instances | jq '.Reservations[].Instances[].InstanceId'"
echo ""
echo "# Instâncias rodando com nome e IP:"
cat << 'EOF'
# aws ec2 describe-instances \
#   --filters "Name=instance-state-name,Values=running" | \
#   jq -r '.Reservations[].Instances[] |
#     "\(.Tags[]|select(.Key=="Name")|.Value) \(.PrivateIpAddress)"'
EOF

# =============================================================================
# EXECUÇÃO DAS FUNÇÕES
# =============================================================================
echo ""
echo "=== Verificando configuração local ==="
verificar_configuracao || true
listar_regioes

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Instale o AWS CLI e configure com: aws configure
2. Execute: aws sts get-caller-identity
3. Liste seus buckets S3: aws s3 ls
4. Experimente os formatos: --output json/table/text
5. Teste uma query JMESPath para filtrar campos específicos
EOF
