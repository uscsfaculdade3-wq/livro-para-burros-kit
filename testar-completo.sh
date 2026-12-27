#!/usr/bin/env bash
# Teste extra (opcional). O testar.sh do livro continua igual.
erros=0
conferir() { if grep -qi -- "$1" index.html; then echo "ok: $2"; else echo "FALHOU: $2"; erros=$((erros+1)); fi; }
test -f index.html || { echo "FALHOU: index.html não encontrado."; exit 1; }
conferir '<!doctype html>' "declaração do HTML"
conferir '<html lang="pt-BR">' "idioma da página (acessibilidade)"
conferir 'charset="utf-8"' "acentos"
conferir 'name="viewport"' "ajuste para celular"
conferir '<title>.*</title>' "título"
conferir '<h1>' "título principal"
for tag in html head body main ul; do conferir "</$tag>" "fechamento de $tag"; done
conferir 'Pão francês: R\$ 1,30' "preço do pão francês"
conferir 'Sonho: R\$ 5,50' "preço do sonho"
conferir 'Panetone: R\$ 30,00' "preço do panetone"
conferir 'Pão de queijo: R\$ 3,50' "preço do pão de queijo"
for alvo in $(grep -oE '(href|src)="[^"#:]+"' index.html | cut -d'"' -f2); do
  test -e "$alvo" || { echo "FALHOU: link quebrado: $alvo"; erros=$((erros+1)); }
done
test "$erros" -eq 0 && echo "PASSOU!" || { echo "$erros problema(s)."; exit 1; }
