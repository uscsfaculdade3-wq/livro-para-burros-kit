#!/usr/bin/env bash
falhou() { echo "FALHOU: $1"; exit 1; }
echo "Conferindo o site da padaria..."
test -f index.html || falhou "index.html não encontrado."
grep -q "<title>" index.html || falhou "a página não tem título."
grep -q "Padaria do Seu Zé" index.html || falhou "o nome da padaria sumiu."
grep -q "Pão francês" index.html || falhou "o pão francês saiu do cardápio."
echo "PASSOU: o site passou nas conferências!"
