# Padaria do Seu Zé

Arquivos prontos do livro "GitHub para Burros", para conferir o que você digitou.

## Arquivos

| Arquivo | Para que serve |
|---|---|
| `index.html` | O site com o cardápio |
| `testar.sh` | Confere se o pão francês está no cardápio |
| `.gitignore` | Lista o que o Git não deve registrar |
| `.github/workflows/testar.yml` | Roda o teste no GitHub |
| `.github/workflows/publicar.yml` | Publica o site no GitHub Pages |

## Como usar

1. Instale o Git (capítulo 4).
2. Copie estes arquivos para a sua pasta `padaria`, inclusive os que começam com ponto.
3. Abrir o site: dê dois cliques em `index.html`.
4. Rodar o teste: abra o Git Bash na pasta e digite `bash testar.sh`. Deve aparecer `PASSOU`.
5. Publicar: em **Settings > Pages**, escolha **GitHub Actions** e envie o projeto para o branch `main`.

Os workflows só funcionam na pasta `.github/workflows/` da raiz do seu repositório.
