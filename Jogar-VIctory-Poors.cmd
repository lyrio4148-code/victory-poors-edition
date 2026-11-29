@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem VIctory Poor's Edition: GTA VI (dump de Xbox Series) num PC de placa de 8 GB e 16 GB de RAM.
rem Uso: dois cliques; na primeira vez escolha o Game.exe (ou game_scarlett_master.exe) do SEU dump na janela que abrir.
rem O caminho fica salvo em caminho-do-jogo.txt nesta pasta (apague o arquivo para trocar).
set "AQUI=%~dp0"
set "JOGO=%~1"
if not defined JOGO if exist "%AQUI%caminho-do-jogo.txt" set /p JOGO=<"%AQUI%caminho-do-jogo.txt"
if not defined JOGO (
  echo Escolha o Game.exe ^(ou game_scarlett_master.exe^) do SEU dump na janela que vai abrir...
  for /f "usebackq delims=" %%i in (`powershell -NoProfile -STA -ExecutionPolicy Bypass -File "%AQUI%scripts\escolher-jogo.ps1"`) do set "JOGO=%%i"
)
if not defined JOGO (
  echo Nao escolheu nada. Arraste o Game.exe do seu dump para esta janela e aperte Enter:
  set /p JOGO=
)
if not defined JOGO goto semjogo
set "JOGO=%JOGO:"=%"
if not exist "%JOGO%" goto semjogo
>"%AQUI%caminho-do-jogo.txt" echo(%JOGO%
if not exist "%AQUI%target\release\victory.exe" (
  echo.
  echo  Esta pasta e o CODIGO-FONTE ^(sem o victory.exe pronto^).
  echo  Para jogar sem compilar, baixe o ZIP pronto em:
  echo     https://github.com/lyrio4148-code/victory-poors-edition/releases
  echo  ^(o arquivo VIctory-Poors-Edition-...-windows.zip, NAO o botao verde Code^)
  echo.
  echo  Quem quiser compilar: instale o Rust ^(rustup.rs^) e as ferramentas de C++ do Visual Studio,
  echo  abra o cmd nesta pasta ^(barra de endereco do Explorador, digite cmd, Enter^) e rode:
  echo     cargo build --release -p victory
  echo.
  pause
  exit /b 2
)
if not exist "%AQUI%target\release\D3D12\D3D12Core.dll" (
  echo Baixando o Direct3D 12 novo da Microsoft ^(Agility SDK, uma vez so, ~22 MB, do NuGet da Microsoft^)...
  echo ^(sem ele o Windows 10 nao roda os shaders traduzidos e o jogo fecha em segundos^)
  powershell -NoProfile -ExecutionPolicy Bypass -File "%AQUI%scripts\get-d3d12.ps1"
)
if not exist "%AQUI%amd-sdk\FidelityFX\bin\amd_fidelityfx_upscaler_dx12.dll" (
  echo Baixando o FSR de PC da AMD ^(uma vez so, ~90 MB, direto do GitHub da AMD^)...
  powershell -NoProfile -ExecutionPolicy Bypass -File "%AQUI%scripts\get-amd-fsr.ps1"
)
if not exist "%AQUI%target\release\D3D12\D3D12Core.dll" (
  echo.
  echo  ATENCAO: o Direct3D 12 novo da Microsoft NAO baixou ^(sem internet ou bloqueado^).
  echo  No Windows 10 o jogo fecha em segundos sem ele. Rode este atalho de novo com internet.
  echo.
  pause
)
if not exist "%AQUI%amd-sdk\FidelityFX\bin\amd_fidelityfx_upscaler_dx12.dll" (
  echo.
  echo  ATENCAO: o FSR de PC da AMD NAO baixou. Sem ele volta o FANTASMA ^(rastros ao girar a camera^).
  echo  Rode este atalho de novo com internet, ou baixe a mao em:
  echo  https://raw.githubusercontent.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK/v2.4.0/Kits/FidelityFX/signedbin/amd_fidelityfx_upscaler_dx12.dll
  echo  e ponha em: "%AQUI%amd-sdk\FidelityFX\bin"
  echo.
  pause
)
set "PLACA_GB=0"
for /f "usebackq delims=" %%g in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%AQUI%scripts\memoria-da-placa.ps1"`) do set "PLACA_GB=%%g"
set "TEXTURAS="
if %PLACA_GB% GEQ 12 set "TEXTURAS=VICTORY_TEXTURE_MIP_DROP = '0'; VICTORY_TEXTURE_ROOM_PERCENT = '88'; "
if %PLACA_GB% GEQ 12 (echo  Placa de %PLACA_GB% GB: texturas na resolucao cheia.) else (echo  Placa de %PLACA_GB% GB: texturas no modo economico de 8 GB.)
echo.
echo  VIctory Poor's Edition. F6 liga e desliga o modo SEM SOMBRA. F1 abre o menu da camada.
echo  Confira na janela preta a linha: FSR upscaling: AMD's upscaler of the PC loaded ^(sem ela, volta o fantasma^).
echo  Feche navegador, Discord, Steam e o que mais puder antes: a RAM e a placa contam.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%AQUI%scripts\play-foxhound.ps1' -Exe '%JOGO%' -SeriesS -Dlss off -Perfil8GB -Max -WarmUsed -WindowKB 256 -WindowTails -WindowShare -FsrUpscale -Port1 -Port2 -More @{ %TEXTURAS%VICTORY_TEXTURE_POOL = '1'; VICTORY_POOL_BLOCK_MB = '4'; VICTORY_POOL_STATS = '1'; VICTORY_PORT_DESCRIPTORS_CHECK = '64'; VICTORY_CARD_ACCOUNTING = '1'; VICTORY_CARD_WINDOWS_ROOM_PERCENT = '88' }"
echo.
pause
exit /b 0
:semjogo
echo Nao achei o jogo. Rode de novo e informe o caminho do Game.exe do seu dump.
pause
exit /b 2
