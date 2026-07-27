@echo off&&cd /D %~dp0
set "CEI_Title=ComfyUI-Easy-Install by ivo v3.7.3"
Title %CEI_Title%
:: Pixaroma Community Edition ::

set "GIT_TERMINAL_PROMPT=0"
set "GIT_ASKPASS=echo"

:: Set Ignoring Large File Storage ::
set GIT_LFS_SKIP_SMUDGE=1

:: Set arguments ::
set "PIPargs=--no-cache-dir --no-warn-script-location --timeout=1000 --retries 10"
set "UVargs=--no-cache --link-mode=copy"

:: Add a path just in case ::
for /f "delims=" %%G in ('cmd /c "where.exe git.exe 2>nul"') do (set "GIT_PATH=%%~dpG")
set "path=%GIT_PATH%;%windir%\System32;%windir%\System32\WindowsPowerShell\v1.0;%localappdata%\Microsoft\WindowsApps"

call :SET_COLORS

:: Non-fatal problems are counted here and reported again at the end ::
set "CEI_WARNINGS=0"
set "CEI_LOG=%~dp0ComfyUI-Easy-Install.log"
>"%CEI_LOG%" echo %CEI_Title%
if not exist "%CEI_LOG%" set "CEI_LOG="

call :NVIDIA_DRIVER_CHECK

:: Check for Existing ComfyUI Folder ::
if exist ComfyUI-Easy-Install if exist "ComfyUI-Easy-Install" (
	echo %warning%WARNING:%reset% '%bold%ComfyUI-Easy-Install%reset%' folder already exists!
	echo %green%Move this file to another folder and run it again.%reset%
	echo Press any key to Exit...&Pause>nul
	exit 1
)

:: Check for Existing Helper-CEI ::
set "HLPR_NAME=Helper-CEI.zip"
if not exist "%HLPR_NAME%" (
	echo %warning%WARNING:%reset% '%bold%%HLPR_NAME%%reset%' not exists!
	echo %green%Unzip the entire package and try again.%reset%
	echo Press any key to Exit...&Pause>nul
	exit 1
)

:: Capture the start time ::
set "start="
for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -command "Get-Date -Format yyyy-MM-dd_HH:mm:ss" 2^>nul') do set start=%%i

:: Show Logo ::
set BGR=%yellow%
set FGR=%green%
echo.
echo    %BGR%0000000000000000000000000000
echo    %BGR%000000000000%FGR%0000%BGR%000000000000
echo    %BGR%0000%FGR%0000000%BGR%0%FGR%0000%BGR%0%FGR%0000000%BGR%0000
echo    %BGR%0000%FGR%0000000%BGR%0%FGR%0000%BGR%0%FGR%0000000%BGR%0000
echo    %BGR%0000%FGR%0000%BGR%0000%FGR%0000%BGR%0000%FGR%0000%BGR%0000
echo    %BGR%0000%FGR%0000%BGR%0000%FGR%0000%BGR%0000%FGR%0000%BGR%0000
echo    %BGR%0000%FGR%0000%BGR%000000000000%FGR%0000%BGR%0000
echo    %BGR%0000%FGR%00000000000000000000%BGR%0000
echo    %BGR%0000%FGR%00000000000000000000%BGR%0000
echo    %BGR%0000000000000000000000000000
echo    %BGR%000000000 %FGR%DESKTOP%BGR% 0000000000
echo.

:: Install/Update Git ::
call :install_git

:: Check if git is installed ::
set "gitversion="
for /F "tokens=*" %%g in ('git --version 2^>nul') do (set gitversion=%%g)
echo %gitversion% | findstr /C:"version">nul&&(
	echo %bold%git%reset% %yellow%is installed%reset%
	echo.) || (
    echo %warning%WARNING:%reset% %bold%'git'%reset% is NOT installed
	echo Please install %bold%'git'%reset% manually from %yellow%https://git-scm.com/%reset% and run this installer again
	echo Press any key to Exit...&Pause>nul
	exit 1
)

:: System folder? ::
md "ComfyUI-Easy-Install"
if not exist "ComfyUI-Easy-Install" (
	cls
	echo %warning%WARNING:%reset% Cannot create folder %yellow%ComfyUI-Easy-Install%reset%
	echo Make sure you are NOT using system folders like %yellow%Program Files, Windows%reset% or system root %yellow%C:\%reset%
	echo %green%Move this file to another folder and run it again.%reset%
	echo Press any key to Exit...&Pause>nul
	exit 1
)
cd "ComfyUI-Easy-Install"
if errorlevel 1 call :fail Cannot enter the ComfyUI-Easy-Install folder

:: Install ComfyUI ::
call :install_comfyui

echo %green%::::::::::::::: %yellow%Pre-installation of required modules%green% :::::::::::::::%reset%
echo.
REM call :uv_install requests==2.31.0 urllib3==2.6.3 charset_normalizer==3.4.4
call :uv_install chardet==5.2.0
call :uv_install scikit-build-core
call :uv_install onnxruntime-gpu
call :uv_install onnx
call :uv_install flet
call :uv_install pywebview
call :uv_install -r ".\ComfyUI\manager_requirements.txt"

if "%CURRENT_CUDA%"=="12.8" (
	call :uv_install https://github.com/JamePeng/llama-cpp-python/releases/download/v0.3.33-cu128-Basic-win-20260315/llama_cpp_python-0.3.33+cu128.basic-cp312-cp312-win_amd64.whl
) else (
	call :uv_install https://github.com/JamePeng/llama-cpp-python/releases/download/v0.3.33-cu130-Basic-win-20260315/llama_cpp_python-0.3.33+cu130.basic-cp312-cp312-win_amd64.whl
)

:: Install working version of stringzilla (damn it) ::
call :uv_install stringzilla==3.12.6
:: Install working version of transformers (damn it again)::
call :uv_install transformers==4.57.6
call :uv_install descript-audio-codec
echo.

:: Install Pixaroma's Related Nodes ::
call :get_node https://github.com/Comfy-Org/ComfyUI-Manager					comfyui-manager
call :get_node https://github.com/yolain/ComfyUI-Easy-Use					ComfyUI-Easy-Use
call :get_node https://github.com/Fannovel16/comfyui_controlnet_aux			comfyui_controlnet_aux
call :get_node https://github.com/rgthree/rgthree-comfy						rgthree-comfy
call :get_node https://github.com/MohammadAboulEla/ComfyUI-iTools			comfyui-itools
call :get_node https://github.com/city96/ComfyUI-GGUF						ComfyUI-GGUF
call :get_node https://github.com/gseth/ControlAltAI-Nodes					controlaltai-nodes
call :get_node https://github.com/lquesada/ComfyUI-Inpaint-CropAndStitch	comfyui-inpaint-cropandstitch
call :get_node https://github.com/1038lab/ComfyUI-RMBG						comfyui-rmbg
call :get_node https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite		comfyui-videohelpersuite
call :get_node https://github.com/shiimizu/ComfyUI-TiledDiffusion			ComfyUI-TiledDiffusion
call :get_node https://github.com/kijai/ComfyUI-KJNodes						comfyui-kjnodes
call :get_node https://github.com/kijai/ComfyUI-WanVideoWrapper				ComfyUI-WanVideoWrapper
call :get_node https://github.com/1038lab/ComfyUI-QwenVL					ComfyUI-QwenVL
call :get_node https://github.com/numz/ComfyUI-SeedVR2_VideoUpscaler		seedvr2_videoupscaler
call :get_node https://github.com/chflame163/ComfyUI_LayerStyle				comfyui_layerstyle
call :get_node https://github.com/kijai/ComfyUI-WanAnimatePreprocess		ComfyUI-WanAnimatePreprocess
call :get_node https://github.com/yolain/ComfyUI-Easy-Sam3					comfyui-easy-sam3
call :get_node https://github.com/kijai/ComfyUI-SCAIL-Pose					ComfyUI-SCAIL-Pose
call :get_node https://github.com/kijai/ComfyUI-MelBandRoFormer				ComfyUI-MelBandRoFormer
call :get_node https://github.com/flybirdxx/ComfyUI-Qwen-TTS				qwen3-tts-comfyui
call :get_node https://github.com/Saganaki22/ComfyUI-FishAudioS2			ComfyUI-fish-audio-s2

call :get_node https://gitlab.com/pixaroma/ComfyUI-Pixaroma.git				ComfyUI-Pixaroma

echo %green%::::::::::::::: %yellow%Installation/Updating SoX%green% :::::::::::::::%reset%
echo.
winget.exe install --id ChrisBagwell.SoX -e --accept-source-agreements --accept-package-agreements --silent
if errorlevel 1 call :warn SoX was not installed - nodes that rely on it may not work
echo.

if not exist ".\ComfyUI\custom_nodes\.disabled" mkdir ".\ComfyUI\custom_nodes\.disabled"

:: Extracting helper folders ::
cd ..\
if errorlevel 1 call :fail Cannot leave the ComfyUI-Easy-Install folder
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Try{Microsoft.PowerShell.Archive\Expand-Archive -LiteralPath '%HLPR_NAME%' -DestinationPath '.' -Force -ErrorAction Stop}catch{Write-Host $_.Exception.Message; exit 1}"
if errorlevel 1 call :fail Failed to extract %HLPR_NAME%

cd ComfyUI-Easy-Install
if errorlevel 1 call :fail Cannot enter the ComfyUI-Easy-Install folder

:: Install Triton ::
if "%CURRENT_CUDA%"=="12.8" (
	.\python_embeded\python.exe -I -m pip install --upgrade --force-reinstall "triton-windows<3.5" %PIPargs%
) else (
	.\python_embeded\python.exe -I -m pip install --upgrade --force-reinstall "triton-windows<3.6" %PIPargs%
)
if errorlevel 1 call :warn Failed to install triton-windows

.\python_embeded\python.exe -I -m pip install --upgrade --force-reinstall "triton-windows<3.6" %PIPargs%
if errorlevel 1 call :warn Failed to install triton-windows

:: Postinstall
.\python_embeded\python.exe -I -m uv pip uninstall pydantic pydantic-core
call :uv_install pydantic
echo.

if exist ".\Add-Ons\Tools\AutoRun.bat" (
	pushd %cd%
	call ".\Add-Ons\Tools\AutoRun.bat" nopause
	if errorlevel 1 call :warn AutoRun.bat reported an error
	popd
	Title %CEI_Title%
	del  ".\Add-Ons\Tools\AutoRun.bat"
) else (
	call :warn Add-Ons\Tools\AutoRun.bat is missing - post-install steps were skipped
)

:: Installing Nunchaku from the Add-ons ::
REM pushd %CD%&&echo.&&call Add-Ons\Nunchaku.bat NoPause&&popd
:: Installing SageAttention from the Add-ons ::
REM pushd %CD%&&echo.&&call Add-Ons\SageAttention.bat NoPause&&popd
:: Installing Insightface from the Add-ons ::
REM pushd %CD%&&echo.&&call Add-Ons\Insightface.bat NoPause&&popd

:: Capture the end time ::
set "end="
set "diff=unknown"
for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -command "Get-Date -Format yyyy-MM-dd_HH:mm:ss" 2^>nul') do set end=%%i
if defined start if defined end (
	for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -command "$s=[datetime]::ParseExact('%start%','yyyy-MM-dd_HH:mm:ss',$null); $e=[datetime]::ParseExact('%end%','yyyy-MM-dd_HH:mm:ss',$null); if($e -lt $s){$e=$e.AddDays(1)}; ($e-$s).TotalSeconds" 2^>nul') do set diff=%%i
)

:: Final Messages ::
if "%CEI_WARNINGS%"=="0" (
	echo %green%::::::::::::::::: Installation Complete ::::::::::::::::%reset%
) else (
	echo %warning%::::::: Installation finished with %CEI_WARNINGS% problem^(s^) :::::::%reset%
	echo %warning%::::::: Some components may be missing or broken :::::::%reset%
	if defined CEI_LOG echo %warning%::::::: Details:%reset% %CEI_LOG%
)
echo %green%::::::::::::::::: Total Running Time:%red% %diff% %green%seconds%reset%
echo %yellow%::::::::::::::::: Press any key to exit ::::::::::::::::%reset%&Pause>nul

if not "%CEI_WARNINGS%"=="0" exit 1
exit 0

::::::::::::::::::::::::::::::::: END :::::::::::::::::::::::::::::::::

:SET_COLORS
set warning=[33m
set    gray=[90m
set     red=[91m
set   green=[92m
set  yellow=[93m
set    blue=[94m
set magenta=[95m
set    cyan=[96m
set   white=[97m
set   reset=[0m
GOTO :EOF

:: Report an unrecoverable problem and stop with a non-zero exit code ::
:fail
echo.
echo %red%ERROR:%reset% %*
call :log ERROR: %*
echo Press any key to Exit...&Pause>nul
exit 1

:: Report a problem the installation can survive and keep it for the final summary ::
:warn
set /a CEI_WARNINGS+=1
echo %warning%WARNING:%reset% %*
call :log WARNING: %*
goto :eof

:log
if not defined CEI_LOG goto :eof
>>"%CEI_LOG%" echo %*
goto :eof

:: uv pip install that reports failures instead of ignoring them ::
:uv_install
.\python_embeded\python.exe -I -m uv pip install %* %UVargs%
if errorlevel 1 call :warn Failed to install %*
goto :eof

:: Exit code 1 when the file is missing or empty ::
:file_not_empty
if not exist "%~1" exit /b 1
if "%~z1"=="0" exit /b 1
exit /b 0

:install_git
:: https://git-scm.com/
echo %green%::::::::::::::: Installing/Updating%yellow% Git %green%:::::::::::::::%reset%
echo.

:: Winget Install: ms-windows-store://pdp/?productid=9NBLGGH4NNS1 ::
winget.exe install --id Git.Git -e --source winget
if errorlevel 1 echo %warning%NOTE:%reset% winget could not install/update git - looking for an existing installation
set "path=%PATH%;%ProgramFiles%\Git\cmd"
echo.
goto :eof

:install_comfyui
:: https://github.com/comfyanonymous/ComfyUI
echo %green%::::::::::::::: Installing%yellow% ComfyUI %green%:::::::::::::::%reset%
echo.

git.exe clone https://github.com/Comfy-Org/ComfyUI ComfyUI
if errorlevel 1 call :fail Failed to clone ComfyUI from https://github.com/Comfy-Org/ComfyUI
if not exist "ComfyUI\requirements.txt" call :fail The cloned ComfyUI folder is incomplete

md python_embeded 2>nul
cd python_embeded
if errorlevel 1 call :fail Cannot create or enter the python_embeded folder

curl.exe -L --progress-bar --ssl-no-revoke --retry 5 --retry-delay 2 -o "python-3.12.10-embed-amd64.zip" "https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip"
if errorlevel 1 curl.exe -L --progress-bar --ssl-no-revoke -k --retry 5 --retry-delay 2 -o "python-3.12.10-embed-amd64.zip" "https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip"
if errorlevel 1 powershell -NoProfile -ExecutionPolicy Bypass -Command "Try{Start-BitsTransfer -Source 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip' -Destination 'python-3.12.10-embed-amd64.zip' -ErrorAction Stop}catch{exit 1}"
if not exist "python-3.12.10-embed-amd64.zip" call :fail Failed to download python-3.12.10-embed-amd64.zip

tar.exe -xmf python-3.12.10-embed-amd64.zip
if errorlevel 1 powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath 'python-3.12.10-embed-amd64.zip' -DestinationPath '.' -Force"
if not exist "python.exe" call :fail Failed to extract python-3.12.10-embed-amd64.zip
erase python-3.12.10-embed-amd64.zip

curl.exe -L --progress-bar --ssl-no-revoke --retry 5 --retry-delay 2 -o "get-pip.py" "https://bootstrap.pypa.io/get-pip.py"
if errorlevel 1 curl.exe -L --progress-bar --ssl-no-revoke -k --retry 5 --retry-delay 2 -o "get-pip.py" "https://bootstrap.pypa.io/get-pip.py"
if errorlevel 1 powershell -NoProfile -ExecutionPolicy Bypass -Command "Try{Start-BitsTransfer -Source 'https://bootstrap.pypa.io/get-pip.py' -Destination 'get-pip.py' -ErrorAction Stop}catch{exit 1}"
if not exist "get-pip.py" call :fail Failed to download get-pip.py

echo ../ComfyUI> python312._pth
echo python312.zip>> python312._pth
echo .>> python312._pth
echo Lib/site-packages>> python312._pth
echo Lib>> python312._pth
echo Scripts>> python312._pth
echo # import site>> python312._pth

echo [global]> pip.ini
echo trusted-host =>> pip.ini
echo     pypi.org>> pip.ini
echo     files.pythonhosted.org>> pip.ini
echo     pypi.python.org>> pip.ini

.\python.exe -I get-pip.py %PIPargs% --trusted-host pypi.org --trusted-host files.pythonhosted.org --trusted-host pypi.python.org
if errorlevel 1 call :fail get-pip.py failed - pip is not available in the embedded Python
REM .\python.exe -I -m pip config set global.trusted-host "pypi.org files.pythonhosted.org pypi.python.org"

.\python.exe -I -m pip install uv==0.9.7 %PIPargs%
if errorlevel 1 call :fail Failed to install uv - the rest of the installation depends on it

if "%CURRENT_CUDA%"=="12.8" (
	.\python.exe -I -m pip install torch==2.8.0 torchvision==0.23.0 torchaudio==2.8.0 --index-url https://download.pytorch.org/whl/cu128 %PIPargs%
) else (
	.\python.exe -I -m pip install torch==2.9.1 torchvision==0.24.1 torchaudio==2.9.1 --index-url https://download.pytorch.org/whl/cu130 %PIPargs%
)
if errorlevel 1 call :fail Failed to install PyTorch for CUDA %CURRENT_CUDA%

.\python.exe -I -m uv pip install pygit2 %UVargs%
if errorlevel 1 call :warn Failed to install pygit2
cd ..\ComfyUI
if errorlevel 1 call :fail Cannot enter the ComfyUI folder

:: Install working version of av!!! ::
..\python_embeded\python.exe -I -m uv pip install av==16.0.1 %UVargs%
if errorlevel 1 call :warn Failed to install av==16.0.1

..\python_embeded\python.exe -I -m uv pip install -r requirements.txt %UVargs%
if errorlevel 1 call :fail Failed to install the ComfyUI requirements
cd ..\
if errorlevel 1 call :fail Cannot leave the ComfyUI folder
echo.
goto :eof

:get_node
set "git_url=%~1"
set "git_folder=%~2"
set "node_dir=.\ComfyUI\custom_nodes\%git_folder%"
echo %green%::::::::::::::: Installing%yellow% %git_folder% %green%:::::::::::::::%reset%
echo.
git.exe clone %git_url% ComfyUI/custom_nodes/%git_folder%
if errorlevel 1 (
	call :warn Failed to clone %git_folder% from %git_url%
	echo.
	goto :eof
)

call :file_not_empty "%node_dir%\requirements.txt"
if not errorlevel 1 call :uv_install -r "%node_dir%\requirements.txt"

call :file_not_empty "%node_dir%\install.py"
if not errorlevel 1 call :run_install_py "%node_dir%\install.py"

echo.
goto :eof

:run_install_py
.\python_embeded\python.exe -I "%~1"
if errorlevel 1 call :warn install.py failed for %git_folder%
goto :eof

:NVIDIA_DRIVER_CHECK
set "NV_MIN=580"
set "CURRENT_CUDA=13.0"

where.exe nvidia-smi.exe >nul 2>&1
if %errorLevel% neq 0 (
    call :warn NVIDIA driver not detected - CUDA %CURRENT_CUDA% packages will still be installed
    GOTO :EOF
)

for /f %%a in ('nvidia-smi --query-gpu^=driver_version --format^=csv^,noheader 2^>nul') do set "NV_FULL=%%a"
for /f "tokens=1 delims=." %%a in ("%NV_FULL%") do set "NV_MAJOR=%%a"

if not defined NV_MAJOR (
    call :warn Unable to read the NVIDIA driver version - CUDA %CURRENT_CUDA% packages will still be installed
    GOTO :EOF
)

if %NV_MAJOR% LSS %NV_MIN% (
	echo.
    echo %red%   Your NVIDIA driver %yellow%^(%NV_FULL%^)%red% is below %yellow%%NV_MIN%%reset%
	echo %warning%   Drivers below %yellow%%NV_MIN%%warning% do not support %yellow%CUDA 13%warning% or newer%reset%
    echo %warning%   Recommendation: Update NVIDIA drivers%reset%
	echo.
	echo %green%   The installation will continue with CUDA 12.8.%reset%
	set "CURRENT_CUDA=12.8"
)

GOTO :EOF