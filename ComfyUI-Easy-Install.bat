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
set "path=%GIT_PATH%;%windir%\System32;%windir%\System32\WindowsPowerShell\v1.0;%localappdata%\Microsoft\WindowsApps

call :SET_COLORS
call :NVIDIA_DRIVER_CHECK

:: Check for Existing ComfyUI Folder ::
if exist "ComfyUI-Easy-Install" (
	call :warn "'%bold%ComfyUI-Easy-Install%reset%' folder already exists!" "%green%Move this file to another folder and run it again.%reset%"
	call :pause_exit
	goto :eof
)

:: Check for Existing Helper-CEI ::
set "HLPR_NAME=Helper-CEI.zip"
if not exist "%HLPR_NAME%" (
	call :warn "'%bold%%HLPR_NAME%%reset%' not exists!" "%green%Unzip the entire package and try again.%reset%"
	call :pause_exit
	goto :eof
)

:: Capture the start time ::
call :timestamp start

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
for /F "tokens=*" %%g in ('git --version') do (set gitversion=%%g)
echo %gitversion% | findstr /C:"version">nul&&(
	echo %bold%git%reset% %yellow%is installed%reset%
	echo.) || (
	call :warn "%bold%'git'%reset% is NOT installed" "Please install %bold%'git'%reset% manually from %yellow%https://git-scm.com/%reset% and run this installer again"
	call :pause_exit
	exit
)

:: System folder? ::
md "ComfyUI-Easy-Install"
if not exist "ComfyUI-Easy-Install" (
	cls
	call :warn "Cannot create folder %yellow%ComfyUI-Easy-Install%reset%" "Make sure you are NOT using system folders like %yellow%Program Files, Windows%reset% or system root %yellow%C:\%reset%" "%green%Move this file to another folder and run it again.%reset%"
	call :pause_exit
	exit
)
cd "ComfyUI-Easy-Install"

:: Absolute path to the embedded interpreter, so helpers work from any folder ::
set "PY=%CD%\python_embeded\python.exe"

:: Install ComfyUI ::
call :install_comfyui

call :section "Pre-installation of" "required modules"
REM call :uv_install requests==2.31.0 urllib3==2.6.3 charset_normalizer==3.4.4
for %%P in ("chardet==5.2.0" "scikit-build-core" "onnxruntime-gpu" "onnx" "flet" "pywebview") do call :uv_install %%~P
call :uv_install -r ".\ComfyUI\manager_requirements.txt"

call :uv_install https://github.com/JamePeng/llama-cpp-python/releases/download/v0.3.33-%CUDA_TAG%-Basic-win-20260315/llama_cpp_python-0.3.33+%CUDA_TAG%.basic-cp312-cp312-win_amd64.whl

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

call :section "Installation/Updating" "SoX"
winget.exe install --id ChrisBagwell.SoX -e --accept-source-agreements --accept-package-agreements --silent
cd .\
echo.

if not exist ".\ComfyUI\custom_nodes\.disabled" mkdir ".\ComfyUI\custom_nodes\.disabled"

:: Extracting helper folders ::
cd ..\
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Microsoft.PowerShell.Archive\Expand-Archive -LiteralPath '%HLPR_NAME%' -DestinationPath '.' -Force"

cd ComfyUI-Easy-Install

:: Install Triton ::
call :pip_install --upgrade --force-reinstall "%TRITON_SPEC%"

:: Postinstall
"%PY%" -I -m uv pip uninstall pydantic pydantic-core
call :uv_install pydantic
echo.

if exist ".\Add-Ons\Tools\AutoRun.bat" (
	pushd %cd%
	call ".\Add-Ons\Tools\AutoRun.bat" nopause
	popd
	Title %CEI_Title%
	del  ".\Add-Ons\Tools\AutoRun.bat"
)

:: Installing Nunchaku from the Add-ons ::
REM pushd %CD%&&echo.&&call Add-Ons\Nunchaku.bat NoPause&&popd
:: Installing SageAttention from the Add-ons ::
REM pushd %CD%&&echo.&&call Add-Ons\SageAttention.bat NoPause&&popd
:: Installing Insightface from the Add-ons ::
REM pushd %CD%&&echo.&&call Add-Ons\Insightface.bat NoPause&&popd

:: Capture the end time ::
call :timestamp end
for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -command "$s=[datetime]::ParseExact('%start%','yyyy-MM-dd_HH:mm:ss',$null); $e=[datetime]::ParseExact('%end%','yyyy-MM-dd_HH:mm:ss',$null); if($e -lt $s){$e=$e.AddDays(1)}; ($e-$s).TotalSeconds"') do set diff=%%i

:: Final Messages ::
echo %green%::::::::::::::::: Installation Complete ::::::::::::::::%reset%
echo %green%::::::::::::::::: Total Running Time:%red% %diff% %green%seconds%reset%
echo %yellow%::::::::::::::::: Press any key to exit ::::::::::::::::%reset%&Pause>nul

exit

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

::::::::::::::::::::::::::::: Shared helpers :::::::::::::::::::::::::::::

:section
:: %~1 = action, %~2 = subject. Prints a banner followed by a blank line
echo %green%::::::::::::::: %~1%yellow% %~2 %green%:::::::::::::::%reset%
echo.
goto :eof

:warn
:: %~1 = warning text, %~2/%~3 = optional extra lines (already colored)
echo %warning%WARNING:%reset% %~1
if not "%~2"=="" echo %~2
if not "%~3"=="" echo %~3
goto :eof

:pause_exit
:: Wait for a key press before the caller terminates the script
echo Press any key to Exit...&Pause>nul
goto :eof

:uv_install
:: Install the given requirement(s) into the embedded python with uv
"%PY%" -I -m uv pip install %* %UVargs%
goto :eof

:pip_install
:: Install the given requirement(s) into the embedded python with pip
"%PY%" -I -m pip install %* %PIPargs%
goto :eof

:timestamp
:: %~1 = name of the variable receiving the current timestamp
for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -command "Get-Date -Format yyyy-MM-dd_HH:mm:ss"') do set "%~1=%%i"
goto :eof

:download
:: %~1 = url, %~2 = destination file. Falls back to curl without revocation
:: checks and then to BITS; aborts the installer when all of them fail
curl.exe -L --progress-bar --ssl-no-revoke --retry 5 --retry-delay 2 -o "%~2" "%~1"
if errorlevel 1 curl.exe -L --progress-bar --ssl-no-revoke -k --retry 5 --retry-delay 2 -o "%~2" "%~1"
if errorlevel 1 powershell -NoProfile -ExecutionPolicy Bypass -Command "Try{Start-BitsTransfer -Source '%~1' -Destination '%~2' -ErrorAction Stop}catch{exit 1}"
if not exist "%~2" (
	echo.
	echo %red%Failed to download %~2%reset%
	call :pause_exit
	exit
)
goto :eof

:file_size
:: %~1 = file. Sets FILE_SIZE to its size in bytes, or 0 when it is missing
set "FILE_SIZE=0"
if not exist "%~1" goto :eof
for %%F in ("%~1") do set "FILE_SIZE=%%~zF"
goto :eof

:cuda_targets
:: %~1 = CUDA version. Selects the matching package versions
set "CURRENT_CUDA=%~1"
if "%~1"=="12.8" (
	set "CUDA_TAG=cu128"
	set "TORCH_SPEC=torch==2.8.0 torchvision==0.23.0 torchaudio==2.8.0"
	set "TRITON_SPEC=triton-windows<3.5"
) else (
	set "CUDA_TAG=cu130"
	set "TORCH_SPEC=torch==2.9.1 torchvision==0.24.1 torchaudio==2.9.1"
	set "TRITON_SPEC=triton-windows<3.6"
)
goto :eof

::::::::::::::::::::::::::::::::: Steps :::::::::::::::::::::::::::::::::

:install_git
:: https://git-scm.com/
call :section "Installing/Updating" "Git"

:: Winget Install: ms-windows-store://pdp/?productid=9NBLGGH4NNS1 ::
winget.exe install --id Git.Git -e --source winget
set "path=%PATH%;%ProgramFiles%\Git\cmd"
echo.
goto :eof

:install_comfyui
:: https://github.com/comfyanonymous/ComfyUI
call :section "Installing" "ComfyUI"

git.exe clone https://github.com/Comfy-Org/ComfyUI ComfyUI

md python_embeded&&cd python_embeded

call :download "https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip" "python-3.12.10-embed-amd64.zip"

tar.exe -xmf python-3.12.10-embed-amd64.zip
if errorlevel 1 powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath 'python-3.12.10-embed-amd64.zip' -DestinationPath '.' -Force"
erase python-3.12.10-embed-amd64.zip

call :download "https://bootstrap.pypa.io/get-pip.py" "get-pip.py"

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

"%PY%" -I get-pip.py %PIPargs% --trusted-host pypi.org --trusted-host files.pythonhosted.org --trusted-host pypi.python.org
REM "%PY%" -I -m pip config set global.trusted-host "pypi.org files.pythonhosted.org pypi.python.org"

call :pip_install uv==0.9.7

call :pip_install %TORCH_SPEC% --index-url https://download.pytorch.org/whl/%CUDA_TAG%

call :uv_install pygit2
cd ..\ComfyUI

:: Install working version of av!!! ::
call :uv_install av==16.0.1

call :uv_install -r requirements.txt
cd ..\
echo.
goto :eof

:get_node
set "git_url=%~1"
set "git_folder=%~2"
call :section "Installing" "%git_folder%"
git.exe clone %git_url% ComfyUI/custom_nodes/%git_folder%

call :file_size ".\ComfyUI\custom_nodes\%git_folder%\requirements.txt"
if not "%FILE_SIZE%"=="0" call :uv_install -r ".\ComfyUI\custom_nodes\%git_folder%\requirements.txt"

call :file_size ".\ComfyUI\custom_nodes\%git_folder%\install.py"
if not "%FILE_SIZE%"=="0" "%PY%" -I ".\ComfyUI\custom_nodes\%git_folder%\install.py"

echo.
goto :eof

:NVIDIA_DRIVER_CHECK
set "NV_MIN=580"
call :cuda_targets 13.0

where.exe nvidia-smi.exe >nul 2>&1
if %errorLevel% neq 0 (
    echo %red%   NVIDIA driver not detected
    GOTO :EOF
)

for /f %%a in ('nvidia-smi --query-gpu^=driver_version --format^=csv^,noheader 2^>nul') do set "NV_FULL=%%a"
for /f "tokens=1 delims=." %%a in ("%NV_FULL%") do set "NV_MAJOR=%%a"

if not defined NV_MAJOR (
    echo %red%   Unable to read NVIDIA driver version
    GOTO :EOF
)

if %NV_MAJOR% LSS %NV_MIN% (
	echo.
    echo %red%   Your NVIDIA driver %yellow%^(%NV_FULL%^)%red% is below %yellow%%NV_MIN%%reset%
	echo %warning%   Drivers below %yellow%%NV_MIN%%warning% do not support %yellow%CUDA 13%warning% or newer%reset%
    echo %warning%   Recommendation: Update NVIDIA drivers%reset%
	echo.
	echo %green%   The installation will continue with CUDA 12.8.%reset%
	call :cuda_targets 12.8
)

GOTO :EOF
