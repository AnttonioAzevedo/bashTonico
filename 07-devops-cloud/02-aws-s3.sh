#!/usr/bin/env bash
# =============================================================================
# AWS S3 - Operações de Armazenamento
# Semana 7: Cloud com AWS
# =============================================================================
# Conceito: S3 (Simple Storage Service) é o serviço de armazenamento de objetos
# da AWS. Escalável, durável (99.999999999%) e amplamente usado para backups,
# assets estáticos, logs e data lakes.
# =============================================================================

set -euo pipefail

# =============================================================================
# OPERAÇÕES BÁSICAS COM S3
# =============================================================================
echo "=== Operações Básicas S3 ==="

echo "# Listar todos os buckets:"
echo "# aws s3 ls"
echo ""
echo "# Listar objetos em um bucket:"
echo "# aws s3 ls s3://meu-bucket/"
echo "# aws s3 ls s3://meu-bucket/pasta/ --recursive"
echo ""
echo "# Copiar arquivo local para S3:"
echo "# aws s3 cp arquivo.txt s3://meu-bucket/destino/"
echo ""
echo "# Copiar arquivo de S3 para local:"
echo "# aws s3 cp s3://meu-bucket/arquivo.txt ./local/"
echo ""
echo "# Sincronizar diretório local com S3:"
echo "# aws s3 sync ./minha-pasta/ s3://meu-bucket/pasta/ --delete"
echo ""
echo "# Remover objeto:"
echo "# aws s3 rm s3://meu-bucket/arquivo.txt"

# =============================================================================
# METADADOS E ACL
# =============================================================================
echo ""
echo "=== Metadados e Controle de Acesso ==="

echo "# Upload com metadados customizados:"
echo "# aws s3 cp arquivo.txt s3://meu-bucket/ \\"
echo "#   --metadata 'ambiente=producao,versao=1.2'"
echo ""
echo "# Upload com content-type explícito:"
echo "# aws s3 cp index.html s3://meu-bucket/ \\"
echo "#   --content-type 'text/html'"
echo ""
echo "# Verificar metadados de um objeto:"
echo "# aws s3api head-object --bucket meu-bucket --key arquivo.txt"

# =============================================================================
# URLs PRÉ-ASSINADAS
# =============================================================================
echo ""
echo "=== URLs Pré-Assinadas (Presigned URLs) ==="

cat << 'EOF'
# Gera URL temporária de download (sem precisar de credenciais AWS):
# aws s3 presign s3://meu-bucket/relatorio.pdf --expires-in 3600
# (válida por 1 hora = 3600 segundos)

# Útil para: compartilhar arquivos privados temporariamente,
# download em aplicações sem exposição de credenciais
EOF

# =============================================================================
# FUNÇÃO DE BACKUP PARA S3
# =============================================================================

# Faz backup de um diretório local para S3
backup_para_s3() {
    local origem="${1:?Informe o diretório de origem}"
    local bucket="${2:?Informe o bucket S3}"
    local prefixo="${3:-backup}"

    # Timestamp para versionar o backup
    local timestamp
    timestamp=$(date +%Y%m%d_%H%M%S)

    local destino="s3://${bucket}/${prefixo}/${timestamp}/"

    echo "[$(date +%H:%M:%S)] Iniciando backup: ${origem} → ${destino}"

    # --storage-class STANDARD_IA: mais barato para backups (acesso infrequente)
    # --sse: Server-Side Encryption
    # aws s3 sync "${origem}" "${destino}" \
    #     --storage-class STANDARD_IA \
    #     --sse AES256 \
    #     --exclude "*.tmp" \
    #     --exclude ".git/*"

    echo "[$(date +%H:%M:%S)] Backup simulado para: ${destino}"
    echo "Flags importantes:"
    echo "  --storage-class STANDARD_IA  (40% mais barato que STANDARD)"
    echo "  --sse AES256                 (criptografia server-side)"
    echo "  --exclude '*.tmp'            (ignora temporários)"
}

# Remove backups mais antigos que N dias
limpar_backups_antigos() {
    local bucket="${1:?Informe o bucket}"
    local prefixo="${2:-backup}"
    local dias="${3:-30}"

    echo "Limpando backups com mais de ${dias} dias em s3://${bucket}/${prefixo}/"

    # Lista objetos mais antigos que N dias e remove
    # aws s3api list-objects-v2 \
    #   --bucket "${bucket}" \
    #   --prefix "${prefixo}/" \
    #   --query "Contents[?LastModified<='$(date -d "-${dias} days" --iso-8601)'].Key" \
    #   --output text | \
    #   xargs -I{} aws s3 rm "s3://${bucket}/{}"

    echo "(simulação - descomente para executar de verdade)"
}

# =============================================================================
# CLASSES DE ARMAZENAMENTO
# =============================================================================
echo ""
echo "=== Classes de Armazenamento S3 ==="
cat << 'EOF'
STANDARD          → Dados acessados com frequência (padrão)
STANDARD_IA       → Acesso infrequente, recuperação mais barata
GLACIER           → Arquivo de longo prazo (recuperação em horas)
GLACIER_IR        → Glacier com recuperação instantânea
INTELLIGENT_TIERING → Move automaticamente entre classes

Estratégia de custo para backups:
  - Backups recentes (0-30 dias): STANDARD
  - Backups antigos (30-90 dias): STANDARD_IA
  - Arquivos (90+ dias):          GLACIER
EOF

# =============================================================================
# EXECUÇÃO DAS FUNÇÕES
# =============================================================================
echo ""
echo "=== Demonstração das funções ==="
backup_para_s3 "/var/log" "meu-bucket-backup" "logs"
limpar_backups_antigos "meu-bucket-backup" "logs" 30

# =============================================================================
# EXERCÍCIO
# =============================================================================
cat << 'EOF'

=== EXERCÍCIO ===
1. Crie um bucket S3: aws s3 mb s3://meu-bucket-teste-$(date +%s)
2. Faça upload de um arquivo: aws s3 cp ex.log s3://seu-bucket/
3. Liste o conteúdo: aws s3 ls s3://seu-bucket/
4. Gere uma URL pré-assinada válida por 5 minutos
5. Sincronize uma pasta local com o bucket
EOF
