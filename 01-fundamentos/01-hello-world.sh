#!/usr/bin/env bash
# =============================================================
# 01 - Hello World e Estrutura de um Script
# Objetivo: entender o shebang, comentários e saída básica
# =============================================================

# O shebang (#!/usr/bin/env bash) diz ao sistema qual interpretador usar.
# Sempre use #!/usr/bin/env bash (mais portável que #!/bin/bash).

echo "Hello, World!"

# echo imprime texto na tela seguido de uma nova linha
echo "Meu primeiro script bash!"

# Variáveis de ambiente disponíveis por padrão:
echo "Usuário: $USER"
echo "Diretório atual: $PWD"
echo "Shell: $SHELL"

# Para executar este script:
#   chmod +x 01-hello-world.sh   → torna o script executável
#   ./01-hello-world.sh           → executa
#   bash 01-hello-world.sh        → executa sem precisar de chmod
#   bash -x 01-hello-world.sh     → executa em modo debug (mostra cada linha)

# EXERCÍCIO:
# Modifique o script para imprimir também a data e hora atual.
# Dica: use o comando: date
