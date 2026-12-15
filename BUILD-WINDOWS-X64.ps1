$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Msys = "C:\msys64"
$Bash = Join-Path $Msys "usr\bin\bash.exe"
$Cygpath = Join-Path $Msys "usr\bin\cygpath.exe"
if (!(Test-Path $Bash)) {
  Write-Host "MSYS2 not found at C:\msys64." -ForegroundColor Yellow
  Write-Host "Install MSYS2 from https://www.msys2.org/ using the default location."
  exit 1
}
if (!(Test-Path (Join-Path $Msys "mingw64\bin\x86_64-w64-mingw32-gcc.exe"))) {
  Write-Host "Installing Windows x64 MinGW toolchain and Make..."
  & $Bash -lc "pacman -S --needed --noconfirm mingw-w64-x86_64-gcc mingw-w64-x86_64-windres make"
  if ($LASTEXITCODE -ne 0) { throw "MSYS2 package installation failed." }
}
$env:PATH = "$Msys\mingw64\bin;$Msys\usr\bin;$env:PATH"
$RootUnix = (& $Cygpath -u $Root).Trim()
$BuildCommand = "cd '$RootUnix' && make clean && make windows"
Write-Host "Building original NPS Log Viewer for Windows x64..."
& $Bash -lc $BuildCommand
if ($LASTEXITCODE -ne 0) { throw "Build failed. Review compiler output above." }
$Exe = Join-Path $Root "nps-logview.exe"
if (!(Test-Path $Exe)) { throw "Build command completed but nps-logview.exe was not generated." }
Write-Host "Build successful: $Exe" -ForegroundColor Green
