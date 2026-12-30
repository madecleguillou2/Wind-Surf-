@echo off
chcp 65001 >nul
setlocal

echo ========================================================
echo   WIND 3D - Compilation C++17 / OpenGL 3.3 (Windows)
echo ========================================================
echo.

where cmake >nul 2>nul
if errorlevel 1 (
  echo [ERREUR] CMake est introuvable dans le PATH.
  echo Installez Visual Studio Community (charge "Developpement Desktop en C++")
  echo puis relancez ce script depuis "Developer Command Prompt for VS".
  echo.
  pause
  exit /b 1
)

where git >nul 2>nul
if errorlevel 1 (
  echo [ERREUR] Git est introuvable dans le PATH.
  echo Git est requis une premiere fois pour telecharger GLFW, GLM, ImGui et miniaudio.
  echo.
  pause
  exit /b 1
)

echo [1/2] Configuration CMake...
cmake -S "%~dp0." -B "%~dp0build" -DCMAKE_BUILD_TYPE=Release
if errorlevel 1 (
  echo.
  echo [ERREUR] La configuration CMake a echoue.
  pause
  exit /b 1
)

echo.
echo [2/2] Compilation Release...
cmake --build "%~dp0build" --config Release --parallel
if errorlevel 1 (
  echo.
  echo [ERREUR] La compilation a echoue. Verifiez le message ci-dessus.
  pause
  exit /b 1
)

echo.
echo ========================================================
echo   SUCCES ! Executable pret :
echo   %~dp0build\Release\wind3d.exe
echo ========================================================
echo.
if exist "%~dp0build\Release\wind3d.exe" (
  echo Lancement de wind3d.exe...
  start "" "%~dp0build\Release\wind3d.exe"
)
pause
