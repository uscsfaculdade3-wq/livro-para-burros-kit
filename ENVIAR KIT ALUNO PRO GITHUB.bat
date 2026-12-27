@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0"

title GitHub - Kit do Aluno

set "REPO=https://github.com/uscsfaculdade3-wq/livro-para-burros-kit.git"
set "EMAIL=358897091+uscsfaculdade3-wq@users.noreply.github.com"
set "LOG=%TEMP%\envio_kit_%RANDOM%.log"
set "MSG=Atualiza Kit do Aluno"

echo.
echo ============================================================
echo             ENVIO DO KIT DO ALUNO
echo ============================================================
echo.
echo Pasta: %CD%
echo Repositorio: %REPO%
echo.

where git >nul 2>nul
if errorlevel 1 goto SEM_GIT

if not exist ".git" goto SEM_REPOSITORIO

for /f "delims=" %%A in ('git rev-parse --show-toplevel 2^>nul') do set "RAIZ=%%A"
if not defined RAIZ goto ERRO

echo Repositorio local:
echo %RAIZ%
echo.

set "URL="
for /f "delims=" %%A in ('git remote get-url origin 2^>nul') do set "URL=%%A"

if not defined URL goto ADICIONAR_REMOTO
if /i not "%URL%"=="%REPO%" goto REMOTO_ERRADO

goto REMOTO_OK

:ADICIONAR_REMOTO
echo Configurando o remoto correto...
git remote add origin "%REPO%"
if errorlevel 1 goto ERRO

:REMOTO_OK

echo Remoto confirmado:
git remote -v

git config user.email "%EMAIL%"
if errorlevel 1 goto ERRO

set "NOME="
for /f "delims=" %%A in ('git config user.name') do set "NOME=%%A"

if not defined NOME (
    set /p NOME=Digite seu nome para os commits:
    if not defined NOME goto ERRO
    git config user.name "%NOME%"
    if errorlevel 1 goto ERRO
)

rem Detectar operacoes pendentes sem descartar nada
for /f "delims=" %%A in ('git rev-parse --git-path rebase-merge') do set "P=%%A"
if exist "%P%" goto OPERACAO_PENDENTE

for /f "delims=" %%A in ('git rev-parse --git-path rebase-apply') do set "P=%%A"
if exist "%P%" goto OPERACAO_PENDENTE

for /f "delims=" %%A in ('git rev-parse --git-path MERGE_HEAD') do set "P=%%A"
if exist "%P%" goto OPERACAO_PENDENTE

for /f "delims=" %%A in ('git rev-parse --git-path CHERRY_PICK_HEAD') do set "P=%%A"
if exist "%P%" goto OPERACAO_PENDENTE

git branch -M main
if errorlevel 1 goto ERRO

echo.
echo Consultando GitHub...
git fetch origin
if errorlevel 1 goto ERRO

echo.
echo Preparando arquivos do Kit...

rem Ignorar os fragmentos de texto acidentais.
rem Os arquivos permanecem no computador.
git -c core.safecrlf=false add -A -- . ^
 ":(exclude)ENVIAR PRO GITHUB*.bat" ^
 ":(exclude)**/ENVIAR PRO GITHUB*.bat" ^
 ":(exclude)CLAUDE.md" ^
 ":(exclude).claude" ^
 ":(exclude).env" ^
 ":(exclude)**/.env" ^
 ":(exclude)**/CLAUDE.md" ^
 ":(exclude)**/.claude/**" ^
 ":(exclude)ar,*" ^
 ":(exclude)*terceiros*"

if errorlevel 1 goto ERRO

echo.
echo Estado dos arquivos:
git status --short

git diff --cached --quiet
if not errorlevel 1 goto SINCRONIZAR

echo.
echo ============================================================
echo           ARQUIVOS PREPARADOS PARA COMMIT
echo ============================================================
git --no-pager diff --cached --name-status

echo.
set "OK="
set /p OK=Confirma a criacao do commit? Digite S:
if /i not "%OK%"=="S" goto CANCELADO

set "MSG="
set /p MSG=Mensagem do commit:
if not defined MSG set "MSG=Atualiza Kit do Aluno"

git commit -m "%MSG%"
if errorlevel 1 goto ERRO

:SINCRONIZAR

echo.
echo Atualizando referencias remotas...
git fetch origin
if errorlevel 1 goto ERRO

git show-ref --verify --quiet refs/remotes/origin/main
if errorlevel 1 goto ENVIAR

git merge-base HEAD origin/main >nul 2>nul
if errorlevel 1 goto HISTORICOS_DIFERENTES

echo.
echo Integrando atualizacoes do GitHub...
git rebase origin/main
if errorlevel 1 goto CONFLITO

:ENVIAR

echo.
echo Enviando exclusivamente o Kit do Aluno...
git push -u origin main
if errorlevel 1 goto ERRO_PUSH

echo.
echo Verificando sincronizacao...
git fetch origin
if errorlevel 1 goto ERRO

set "AHEAD="
set "BEHIND="

for /f "tokens=1,2" %%A in ('git rev-list --left-right --count main...origin/main') do (
    set "AHEAD=%%A"
    set "BEHIND=%%B"
)

if not "%AHEAD%"=="0" goto DIVERGENCIA
if not "%BEHIND%"=="0" goto DIVERGENCIA

echo.
echo ============================================================
echo          KIT ENVIADO E SINCRONIZADO
echo ============================================================
echo.
echo Repositorio:
echo %REPO%
echo.
git log -1 --oneline
echo.
echo Situacao:
git status -sb
echo.
echo Arquivos locais ignorados continuam no computador.
echo.
echo Confira:
echo https://github.com/uscsfaculdade3-wq/livro-para-burros-kit
goto FIM

:CONFLITO
echo.
echo ============================================================
echo        CONFLITO EXIGE RESOLUCAO
echo ============================================================
echo.
echo Nenhuma versao sera escolhida automaticamente.
echo O Git preservara os arquivos e o estado do rebase.
git status
goto FIM

:OPERACAO_PENDENTE
echo.
echo Existe uma operacao Git pendente.
echo O BAT nao vai descartar nem resolver conflitos por suposicao.
git status
goto FIM

:HISTORICOS_DIFERENTES
echo.
echo Os historicos local e remoto nao possuem base comum.
echo Nenhuma integracao automatica sera feita.
goto FIM

:ERRO_PUSH
echo.
echo Falha no envio ao GitHub.
echo Verifique a conexao e tente novamente.
git status -sb
goto FIM

:DIVERGENCIA
echo.
echo A verificacao encontrou diferencas entre local e remoto.
echo Nenhum envio forcado sera feito.
git status -sb
goto FIM

:REMOTO_ERRADO
echo.
echo ERRO: remoto diferente do esperado.
echo Encontrado: %URL%
echo Esperado: %REPO%
goto FIM

:SEM_REPOSITORIO
echo.
echo ERRO: esta pasta nao possui repositorio Git proprio.
goto FIM

:SEM_GIT
echo.
echo Git nao encontrado.
echo https://git-scm.com/download/win
goto FIM

:CANCELADO
echo.
echo Operacao cancelada.
goto FIM

:ERRO
echo.
echo OPERACAO NAO CONCLUIDA.
if exist "%LOG%" type "%LOG%"
git status -sb
goto FIM

:FIM
if exist "%LOG%" del /q "%LOG%" >nul 2>nul
echo.
pauseendlocal
