
@echo off
setlocal DisableDelayedExpansion

rem ============================================================
rem ENVIO INDEPENDENTE DO KIT DO ALUNO PARA O GITHUB
rem Repositorio: uscsfaculdade3-wq/livro-para-burros-kit
rem ============================================================

cd /d "%~dp0"

set "REPO=https://github.com/uscsfaculdade3-wq/livro-para-burros-kit.git"
set "EMAIL=358897091+uscsfaculdade3-wq@users.noreply.github.com"
set "USUARIO=uscsfaculdade3-wq"
set "LOG=%TEMP%\envio_kit_aluno_%RANDOM%.log"
set "MSG=Atualiza Kit do Aluno"

echo.
echo ============================================================
echo          ENVIO DO KIT DO ALUNO PARA O GITHUB
echo ============================================================
echo.
echo Pasta local: %CD%
echo Repositorio: %REPO%
echo E-mail: %EMAIL%
echo.
echo ATENCAO: O repositorio e PUBLICO.
echo Confira se esta e realmente a pasta do KIT DO ALUNO.
echo.
pause

rem ------------------------------------------------------------
rem 1. VERIFICAR GIT
rem ------------------------------------------------------------

where git >nul 2>nul
if errorlevel 1 goto SEM_GIT

git --version
echo.

rem ------------------------------------------------------------
rem 2. CRIAR REPOSITORIO INDEPENDENTE NESTA PASTA
rem Mesmo que exista outro repositorio na pasta superior.
rem ------------------------------------------------------------

if exist ".git" goto REPOSITORIO_EXISTE

echo Criando repositorio Git independente nesta pasta...
git init -b main > "%LOG%" 2>&1
if errorlevel 1 goto ERRO_LOG

goto CONFIGURAR

:REPOSITORIO_EXISTE

echo Repositorio Git proprio encontrado nesta pasta.

if exist ".git\rebase-merge" goto OPERACAO_PENDENTE
if exist ".git\rebase-apply" goto OPERACAO_PENDENTE
if exist ".git\MERGE_HEAD" goto OPERACAO_PENDENTE

:CONFIGURAR

rem ------------------------------------------------------------
rem 3. CONFIGURAR IDENTIDADE
rem ------------------------------------------------------------

set "NOME="
for /f "delims=" %%A in ('git config user.name') do set "NOME=%%A"

if defined NOME goto CONFIGURAR_EMAIL

set /p NOME=Digite seu nome para os commits:
if not defined NOME goto CONFIGURAR

git config user.name "%NOME%"
if errorlevel 1 goto ERRO

:CONFIGURAR_EMAIL

git config user.email "%EMAIL%"
if errorlevel 1 goto ERRO

git config credential.https://github.com.username %USUARIO%
if errorlevel 1 goto ERRO

rem ------------------------------------------------------------
rem 4. VERIFICAR E CONFIGURAR O REMOTO
rem ------------------------------------------------------------

set "URL="
for /f "delims=" %%A in ('git remote get-url origin 2^>nul') do set "URL=%%A"

if not defined URL goto ADICIONAR_REMOTO

if /i "%URL%"=="%REPO%" goto REMOTO_CORRETO

echo.
echo O repositorio remoto desta pasta e diferente do esperado.
echo Remoto encontrado: %URL%
echo Remoto esperado: %REPO%
echo.
echo O script nao vai substituir outro endereco automaticamente.
goto FIM

:ADICIONAR_REMOTO

echo.
echo Adicionando repositorio remoto...
git remote add origin "%REPO%"
if errorlevel 1 goto ERRO

goto REMOTO_CORRETO

:REMOTO_CORRETO

echo.
echo Repositorio remoto confirmado:
git remote -v

rem ------------------------------------------------------------
rem 5. DEFINIR BRANCH
rem ------------------------------------------------------------

git branch -M main
if errorlevel 1 goto ERRO

rem ------------------------------------------------------------
rem 6. PREPARAR ARQUIVOS
rem ------------------------------------------------------------

echo.
echo Preparando arquivos do Kit do Aluno...

git add -A -- . ":(exclude)CLAUDE.md" ":(exclude).claude" ":(exclude).env" ":(exclude)**/.env" ":(exclude)**/CLAUDE.md" ":(exclude)**/.claude/**" > "%LOG%" 2>&1

if errorlevel 1 goto ERRO_LOG

git diff --cached --quiet
if not errorlevel 1 goto SEM_ALTERACOES

echo.
echo ============================================================
echo ARQUIVOS QUE SERAO PUBLICADOS
echo ============================================================
git --no-pager diff --cached --name-status

echo.
echo ATENCAO: Confira os arquivos antes de publicar.
set "OK="
set /p OK=Digite S para confirmar o envio:

if /i not "%OK%"=="S" goto CANCELADO

rem ------------------------------------------------------------
rem 7. CRIAR COMMIT
rem ------------------------------------------------------------

echo.
echo Criando commit...

set "ARQUIVO_MSG=%TEMP%\kit_aluno_msg_%RANDOM%.txt"
>"%ARQUIVO_MSG%" echo %MSG%

git commit -F "%ARQUIVO_MSG%" > "%LOG%" 2>&1
set "RC=%errorlevel%"

del /q "%ARQUIVO_MSG%" >nul 2>nul

type "%LOG%"

if not "%RC%"=="0" goto ERRO

goto SINCRONIZAR

:SEM_ALTERACOES

echo.
echo Nenhuma alteracao nova encontrada nos arquivos.
echo Verificando se existe algo pendente para sincronizar...

rem ------------------------------------------------------------
rem 8. CONSULTAR REPOSITORIO REMOTO
rem ------------------------------------------------------------

:SINCRONIZAR

echo.
echo Consultando GitHub...

git ls-remote --exit-code --heads origin main > "%LOG%" 2>&1
set "RC=%errorlevel%"

if "%RC%"=="2" goto ENVIAR
if not "%RC%"=="0" goto ERRO_LOG

rem ------------------------------------------------------------
rem 9. BAIXAR E INTEGRAR ALTERACOES REMOTAS
rem ------------------------------------------------------------

echo.
echo Baixando atualizacoes do GitHub...

git fetch origin main > "%LOG%" 2>&1
set "RC=%errorlevel%"
type "%LOG%"

if not "%RC%"=="0" goto ERRO

echo.
echo Integrando arquivos locais e remotos...

git merge --no-edit --allow-unrelated-histories origin/main > "%LOG%" 2>&1
set "RC=%errorlevel%"
type "%LOG%"

if not "%RC%"=="0" goto CONFLITO

rem ------------------------------------------------------------
rem 10. ENVIAR PARA O GITHUB
rem ------------------------------------------------------------

:ENVIAR

echo.
echo Enviando Kit do Aluno para o GitHub...

git push -u origin main > "%LOG%" 2>&1
set "RC=%errorlevel%"

type "%LOG%"

if not "%RC%"=="0" goto ERRO

rem ------------------------------------------------------------
rem 11. CONFERENCIA FINAL
rem ------------------------------------------------------------

echo.
echo ============================================================
echo             ENVIO CONCLUIDO COM SUCESSO
echo ============================================================
echo.
echo Repositorio:
echo %REPO%
echo.
echo Branch:
echo main
echo.
echo Ultimo commit:
git log -1 --oneline
echo.
echo Situacao local:
git status -sb
echo.
echo Abra o repositorio para conferir:
echo https://github.com/uscsfaculdade3-wq/livro-para-burros-kit
goto FIM

rem ------------------------------------------------------------
rem TRATAMENTO DE ERROS
rem ------------------------------------------------------------

:CONFLITO

echo.
echo ============================================================
echo CONFLITO NA INTEGRACAO
echo ============================================================
echo.
echo O Git encontrou arquivos que precisam de resolucao manual.
echo Nenhuma alteracao sera apagada automaticamente.
echo.
echo Execute no Git Bash:
echo git status
echo.
echo Resolva os conflitos antes de tentar novo envio.
goto FIM

:OPERACAO_PENDENTE

echo.
echo Existe uma operacao Git pendente nesta pasta.
echo O script nao vai cancela-la automaticamente.
echo Execute git status para verificar.
goto FIM

:CANCELADO

echo.
echo Envio cancelado pelo usuario.
goto FIM

:SEM_GIT

echo.
echo Git nao encontrado.
echo Instale pelo endereco:
echo https://git-scm.com/download/win
goto FIM

:ERRO_LOG

echo.
echo ============================================================
echo ERRO NO GIT
echo ============================================================
if exist "%LOG%" type "%LOG%"
goto FIM

:ERRO

echo.
echo ============================================================
echo OPERACAO NAO CONCLUIDA
echo ============================================================
echo Verifique a mensagem de erro acima.
echo Nenhum envio foi confirmado.

:FIM

if exist "%LOG%" del /q "%LOG%" >nul 2>nul

echo.
pause
