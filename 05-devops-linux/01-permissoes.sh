#!/usr/bin/env bash
# =============================================================
# 01 - Permissões de Arquivo
# Objetivo: entender e gerenciar permissões Unix (chmod, chown)
# =============================================================

TMPDIR_TEST="/tmp/perm-teste-$$"
mkdir -p "$TMPDIR_TEST"
trap "rm -rf $TMPDIR_TEST" EXIT

echo "=== ls -l: lendo permissões ==="
ls -la "$TMPDIR_TEST/.."  | head -10

echo ""
echo "Interpretando: -rwxr-xr--"
echo "  - = arquivo regular (d=dir, l=link)"
echo "  rwx = dono: leitura+escrita+execução"
echo "  r-x = grupo: leitura+execução"
echo "  r-- = outros: apenas leitura"

echo ""
echo "=== chmod: alterar permissões ==="

# Modo simbólico
touch "$TMPDIR_TEST/script.sh"
chmod u+x "$TMPDIR_TEST/script.sh"   # dono pode executar
chmod g-w "$TMPDIR_TEST/script.sh"   # grupo não pode escrever
chmod o-rwx "$TMPDIR_TEST/script.sh" # outros sem acesso

echo "Após chmod simbólico:"
ls -la "$TMPDIR_TEST/script.sh"

# Modo octal (mais comum em scripts)
# 4=leitura, 2=escrita, 1=execução
# 755 = rwxr-xr-x (scripts executáveis)
# 644 = rw-r--r-- (arquivos de config)
# 600 = rw------- (chaves privadas!)
# 777 = NUNCA EM PRODUÇÃO

echo ""
echo "Permissões comuns:"
for PERM in 755 644 600 640 700; do
    touch "$TMPDIR_TEST/file_$PERM"
    chmod $PERM "$TMPDIR_TEST/file_$PERM"
    echo "  chmod $PERM → $(ls -la "$TMPDIR_TEST/file_$PERM" | awk '{print $1}')"
done

echo ""
echo "=== chown: alterar dono e grupo ==="
echo "Sintaxe: chown usuario:grupo arquivo"
echo "Exemplos (requer sudo — apenas demonstração):"
echo "  sudo chown www-data:www-data /var/www/html"
echo "  sudo chown -R deploy:deploy /opt/myapp"
echo "  sudo chown root:root /etc/passwd"

echo ""
echo "=== umask: permissão padrão de novos arquivos ==="
echo "umask atual: $(umask)"
echo "  022 → novos arquivos: 644, novos dirs: 755"
echo "  027 → novos arquivos: 640, novos dirs: 750 (mais restritivo)"

echo ""
echo "=== Bits especiais ==="
echo "setuid (4xxx): executa com permissões do dono"
echo "  ls -la /usr/bin/passwd (exemplo clássico)"
ls -la /usr/bin/passwd 2>/dev/null

echo ""
echo "setgid (2xxx): herda grupo do diretório pai"
echo "sticky bit (1xxx): só dono pode deletar (/tmp)"
ls -lad /tmp

echo ""
echo "=== Verificando permissões em scripts ==="
function verificar_permissao {
    local ARQUIVO="$1"
    local PERM_NECESSARIA="$2"  # r, w, ou x

    case "$PERM_NECESSARIA" in
        r) [ -r "$ARQUIVO" ] && echo "[OK] $ARQUIVO é legível"    || echo "[FAIL] $ARQUIVO sem leitura" ;;
        w) [ -w "$ARQUIVO" ] && echo "[OK] $ARQUIVO é gravável"   || echo "[FAIL] $ARQUIVO sem escrita" ;;
        x) [ -x "$ARQUIVO" ] && echo "[OK] $ARQUIVO é executável" || echo "[FAIL] $ARQUIVO sem execução" ;;
    esac
}

echo "Verificações de permissão:"
verificar_permissao "/etc/hostname" "r"
verificar_permissao "/etc/shadow" "r"
verificar_permissao "/bin/bash" "x"

# EXERCÍCIO:
# Crie um script que recebe um arquivo como argumento e imprime
# um relatório de permissões: dono, grupo, permissões em octal e simbólico.
# Dica: stat -c "%U %G %a %A" arquivo
