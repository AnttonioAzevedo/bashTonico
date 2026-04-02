#!/usr/bin/env bash
# =============================================================================
# AWS EC2 - Gerenciamento de Instâncias
# Semana 7: Cloud com AWS
# =============================================================================
# Conceito: EC2 (Elastic Compute Cloud) fornece servidores virtuais na AWS.
# Scripts bash para gerenciar instâncias são essenciais em automação DevOps:
# provisioning, scaling, deployments e manutenção.
# =============================================================================

set -euo pipefail

# =============================================================================
# LISTAGEM DE INSTÂNCIAS
# =============================================================================
echo "=== Listar Instâncias EC2 ==="

echo "# Todas as instâncias (com query JMESPath):"
cat << 'EOF'
# aws ec2 describe-instances \
#   --query 'Reservations[].Instances[].[
#     InstanceId,
#     State.Name,
#     InstanceType,
#     PublicIpAddress,
#     Tags[?Key==`Name`].Value|[0]
#   ]' \
#   --output table
EOF

echo ""
echo "# Apenas instâncias rodando:"
cat << 'EOF'
# aws ec2 describe-instances \
#   --filters "Name=instance-state-name,Values=running" \
#   --query 'Reservations[].Instances[].[InstanceId,PublicIpAddress]' \
#   --output text
EOF

# =============================================================================
# FILTRO POR TAGS
# =============================================================================
echo ""
echo "=== Filtrar por Tags ==="

cat << 'EOF'
# Instâncias com tag Ambiente=producao:
# aws ec2 describe-instances \
#   --filters \
#     "Name=tag:Ambiente,Values=producao" \
#     "Name=instance-state-name,Values=running" \
#   --query 'Reservations[].Instances[].InstanceId' \
#   --output text

# Prática comum: usar tags para organizar recursos
# Tags recomendadas: Name, Ambiente, Projeto, Responsavel, CentrodeCusto
EOF

# =============================================================================
# CICLO DE VIDA
# =============================================================================
echo ""
echo "=== Ciclo de Vida das Instâncias ==="

echo "# Iniciar instância:"
echo "# aws ec2 start-instances --instance-ids i-1234567890abcdef0"
echo ""
echo "# Parar instância (preserva dados):"
echo "# aws ec2 stop-instances --instance-ids i-1234567890abcdef0"
echo ""
echo "# Reiniciar instância:"
echo "# aws ec2 reboot-instances --instance-ids i-1234567890abcdef0"
echo ""
echo "# Terminar instância (DESTRUTIVO - apaga tudo):"
echo "# aws ec2 terminate-instances --instance-ids i-1234567890abcdef0"

# =============================================================================
# AGUARDAR ESTADO
# =============================================================================
echo ""
echo "=== Aguardar Estado ==="

cat << 'EOF'
# Aguarda a instância ficar rodando (bloqueante):
# aws ec2 wait instance-running --instance-ids i-1234567890abcdef0

# Aguarda a instância parar:
# aws ec2 wait instance-stopped --instance-ids i-1234567890abcdef0

# Aguarda status checks passarem (pronta para uso):
# aws ec2 wait instance-status-ok --instance-ids i-1234567890abcdef0

# Útil em scripts de deploy: iniciar instância e esperar estar pronta
EOF

# =============================================================================
# FUNÇÕES UTILITÁRIAS
# =============================================================================

# Obtém o IP público de uma instância pelo ID
obter_ip_publico() {
    local instance_id="${1:?Informe o ID da instância}"

    # aws ec2 describe-instances \
    #   --instance-ids "${instance_id}" \
    #   --query 'Reservations[0].Instances[0].PublicIpAddress' \
    #   --output text

    echo "18.234.56.78 (simulado para ${instance_id})"
}

# Obtém o status de uma instância
status_instancia() {
    local instance_id="${1:?Informe o ID da instância}"

    # aws ec2 describe-instances \
    #   --instance-ids "${instance_id}" \
    #   --query 'Reservations[0].Instances[0].State.Name' \
    #   --output text

    echo "running (simulado)"
}

# Lista IDs de instâncias por tag
listar_por_tag() {
    local chave="${1:?Informe a chave da tag}"
    local valor="${2:?Informe o valor da tag}"

    echo "Instâncias com ${chave}=${valor}:"

    # aws ec2 describe-instances \
    #   --filters "Name=tag:${chave},Values=${valor}" \
    #   --query 'Reservations[].Instances[].InstanceId' \
    #   --output text

    echo "i-0abc123 i-0def456 (simulado)"
}

# =============================================================================
# SSM SESSION MANAGER (alternativa ao SSH)
# =============================================================================
echo ""
echo "=== SSM Session Manager ==="

cat << 'EOF'
# Conectar em instância SEM SSH (mais seguro - sem porta 22 exposta):
# aws ssm start-session --target i-1234567890abcdef0

# Executar comando remoto via SSM:
# aws ssm send-command \
#   --instance-ids i-1234567890abcdef0 \
#   --document-name AWS-RunShellScript \
#   --parameters commands='["df -h", "free -m"]'

# Pré-requisitos:
# 1. SSM Agent instalado na instância (padrão em Amazon Linux 2)
# 2. IAM Role com permissão AmazonSSMManagedInstanceCore
# 3. aws session-manager-plugin instalado localmente

# Vantagens: sem gerenciar chaves SSH, auditoria via CloudTrail
EOF

# =============================================================================
# EXECUÇÃO DAS FUNÇÕES
# =============================================================================
echo ""
echo "=== Demonstração ==="
obter_ip_publico "i-0abc123def456"
status_instancia "i-0abc123def456"
listar_por_tag "Ambiente" "producao"

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Liste suas instâncias EC2: aws ec2 describe-instances --output table
2. Filtre só as instâncias com estado "running"
3. Crie uma função que receba um nome de tag e liste as instâncias
4. Experimente o SSM Session Manager (se tiver instância com SSM Agent)
EOF
