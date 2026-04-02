#!/usr/bin/env bash
# =============================================================
# 01 - find: busca avançada de arquivos
# Objetivo: localizar arquivos por nome, tipo, tamanho e data
# =============================================================

echo "=== find básico ==="
# Sintaxe: find <onde> <critérios> <ação>
echo "Scripts .sh no projeto:"
find /home/tony/projects/bash -name "*.sh" | head -5

echo ""
echo "=== find por tipo ==="
# -type f → arquivo regular
# -type d → diretório
# -type l → link simbólico
echo "Apenas diretórios em /tmp:"
find /tmp -maxdepth 1 -type d 2>/dev/null | head -5

echo ""
echo "=== find por nome (case insensitive) ==="
echo "Arquivos que começam com 'bash' (qualquer case):"
find /usr -iname "bash*" -type f 2>/dev/null | head -5

echo ""
echo "=== find por tamanho ==="
# +N → maior que N, -N → menor que N
# c=bytes, k=kilobytes, M=megabytes
echo "Arquivos > 1MB em /var/log:"
find /var/log -size +1M -type f 2>/dev/null | head -5

echo ""
echo "=== find por data de modificação ==="
# -mtime N → modificado exatamente N dias atrás
# -mtime +N → mais de N dias atrás
# -mtime -N → menos de N dias atrás
echo "Arquivos modificados nas últimas 24h em /tmp:"
find /tmp -mtime -1 -type f 2>/dev/null | head -5

echo ""
echo "=== find com -exec ==="
# Executa um comando para cada arquivo encontrado
# {} = placeholder para o arquivo encontrado
# \; = fim do comando exec
echo "Permissões dos .sh no projeto:"
find /home/tony/projects/bash -name "*.sh" -exec ls -la {} \; 2>/dev/null | head -5

echo ""
echo "=== find com -exec e + (mais eficiente) ==="
# + agrupa todos os resultados em uma chamada (mais rápido que \;)
echo "Contando linhas de todos .sh:"
find /home/tony/projects/bash -name "*.sh" -exec wc -l {} + 2>/dev/null | tail -3

echo ""
echo "=== find com -maxdepth e -mindepth ==="
echo "Apenas arquivos no primeiro nível do projeto:"
find /home/tony/projects/bash -maxdepth 1 -type f

echo ""
echo "=== find com múltiplos critérios ==="
# -a (AND padrão), -o (OR), ! (NOT)
echo "Arquivos .sh menores que 5KB:"
find /home/tony/projects/bash -name "*.sh" -size -5k -type f 2>/dev/null

echo ""
echo "=== Caso de uso DevOps: limpeza de arquivos temporários ==="
echo "Simulando busca de arquivos .tmp mais velhos que 7 dias:"
echo "(find /tmp -name '*.tmp' -mtime +7 -exec rm {} \;)"
echo "Arquivos .tmp encontrados em /tmp:"
find /tmp -name "*.tmp" 2>/dev/null | head -5

# EXERCÍCIO:
# Use find para localizar todos os arquivos de log em /var/log
# que foram modificados nos últimos 7 dias e têm mais de 100KB.
# Para cada um, exiba: nome do arquivo e tamanho.
# Dica: find /var/log -name "*.log" -mtime -7 -size +100k -exec ls -lh {} \;
