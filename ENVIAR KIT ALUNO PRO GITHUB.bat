@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"
set "REPO=https://github.com/uscsfaculdade3-wq/livro-para-burros-kit.git"
set "EMAIL=358897091+uscsfaculdade3-wq@users.noreply.github.com"
set "LOG=%TEMP%\envio_kit_aluno_%RANDOM%.log"

echo ===== Enviar KIT DO ALUNO para o GitHub =====
echo Pasta: %CD%
echo Destino: %REPO%
echo Repositorio publico. Pressione ENTER para continuar.
pause >nul

where git >nul 2>nul
if errorlevel 1 goto SEMGIT

rem Verifica se a pasta pertence a outro repositorio
if exist ".git" goto JA_EXISTE
git rev-parse --is-inside-work-tree >nul 2>nul
if not errorlevel 1 goto REPO_PAI
git init -b main
if errorlevel 1 goto ERRO
goto CONFIGURAR

:JA_EXISTE
if not exist ".git\" goto REPO_INVALIDO
if exist ".git\rebase-merge" goto REBASE
if exist ".git\rebase-apply" goto REBASE
if exist ".git\MERGE_HEAD" goto REBASE

:CONFIGURAR
set "GNOME="
for /f "delims=" %%A in ('git config user.name') do set "GNOME=%%A"
if defined GNOME goto EMAIL
set /p GNOME=Seu nome para aparecer nos commits: 
if not defined GNOME goto CONFIGURAR
git config user.name "%GNOME%"
if errorlevel 1 goto ERRO

:EMAIL
git config user.email "%EMAIL%"
if errorlevel 1 goto ERRO

rem --- Faz o login pedir a conta certa ---
git config credential.https://github.com.username uscsfaculdade3-wq
set "URL="
for /f "delims=" %%A in ('git remote get-url origin 2^>nul') do set "URL=%%A"
if not defined URL goto NOVO_REMOTO
rem --- Troca o endereco da conta antiga pelo da conta nova ---
if /i not "%URL%"=="https://github.com/ebj355/livro-para-burros-kit.git" goto CONFERE
git remote set-url origin "%REPO%"
if errorlevel 1 goto ERRO
set "URL=%REPO%"
:CONFERE
if /i "%URL%"=="%REPO%" goto PREPARAR
echo O endereco configurado nesta pasta e diferente do esperado.
echo Configurado: %URL%
echo Nada foi enviado. Confira antes de continuar.
goto FIM

:NOVO_REMOTO
git remote add origin "%REPO%"
if errorlevel 1 goto ERRO

:PREPARAR
git -c core.safecrlf=false add -A -- . ":(exclude)CLAUDE.md" ":(exclude).claude" ":(exclude).env" ":(exclude)ENVIAR PRO GITHUB.bat" > "%LOG%" 2>&1
if errorlevel 1 goto ERRO_LOG
git diff --cached --quiet
if errorlevel 1 goto CONFIRMAR
echo Nenhuma mudanca nova para registrar.
goto SINCRONIZAR

:CONFIRMAR
echo.
echo Arquivos que entrarao no commit:
git --no-pager diff --cached --name-status
echo.
set "OK="
set /p OK=Repositorio PUBLICO. Pode continuar? Digite S para sim: 
if /i not "%OK%"=="S" goto CANCELADO
set "MSG="
set /p MSG=Descreva a mudanca, ou aperte Enter para usar uma mensagem padrao: 
if not defined MSG set "MSG=Atualiza kit do aluno"
set "ARQUIVO_MSG=%TEMP%\commit_kit_%RANDOM%.txt"
>"%ARQUIVO_MSG%" echo %MSG%
git commit -F "%ARQUIVO_MSG%" > "%LOG%" 2>&1
set "RC=%errorlevel%"
del /q "%ARQUIVO_MSG%" >nul 2>nul
type "%LOG%"
if not "%RC%"=="0" goto ERRO

:SINCRONIZAR
git branch -M main
if errorlevel 1 goto ERRO
git ls-remote --exit-code --heads origin main > "%LOG%" 2>&1
set "RC=%errorlevel%"
if "%RC%"=="2" goto ENVIAR
if not "%RC%"=="0" goto ERRO_LOG
echo.
echo Sincronizando com o GitHub...
git pull --rebase origin main > "%LOG%" 2>&1
set "RC=%errorlevel%"
type "%LOG%"
if "%RC%"=="0" goto ENVIAR
if exist ".git\rebase-merge" goto CONFLITO
if exist ".git\rebase-apply" goto CONFLITO
goto ERRO

:ENVIAR
echo.
git push -u origin main > "%LOG%" 2>&1
if errorlevel 1 goto ERRO_LOG
type "%LOG%"
echo.
echo ===== Envio concluido com sucesso! =====
goto FIM

:CONFLITO
echo Houve conflito. O envio nao foi concluido.
echo Abra o terminal na pasta e execute git status.
echo Seus arquivos nao foram sobrescritos automaticamente.
goto FIM

:REBASE
echo Existe uma operacao Git pendente. O script nao vai cancela-la automaticamente.
echo Execute git status para verificar.
goto FIM

:REPO_PAI
echo Esta pasta pertence a outro repositorio Git.
echo O script nao vai criar um repositorio dentro dele automaticamente.
goto FIM

:REPO_INVALIDO
echo Esta pasta contem um arquivo .git em vez de uma pasta .git.
echo Confira a configuracao antes de continuar.
goto FIM

:CANCELADO
echo Envio cancelado. Nenhuma mudanca foi publicada.
goto FIM

:SEMGIT
echo Instale o Git: https://git-scm.com/download/win
goto FIM

:ERRO_LOG
type "%LOG%"
:ERRO
echo ===== DEU ERRO. Leia a mensagem acima. =====
:FIM
if exist "%LOG%" del /q "%LOG%" >nul 2>nul
echo.
pause
