# Builds libcurl (with SFTP support through libssh2) for Win32 and x64 with MSVC,
# and installs the headers, import libraries and DLLs into this folder.
#
# Usage:
#   .\BuildCurl.ps1 -CurlSource <path to extracted curl-x.y.z> -Libssh2Source <path to extracted libssh2-x.y.z>
#
# Requirements: CMake 4.2 or newer and Visual Studio 2026 with the C++ workload.
# Download the sources from https://curl.se/download/ and https://libssh2.org/download/
# and check the .asc signatures before building.
#
# The result is a single libcurl.dll per platform that has libssh2 linked in statically.
# TLS uses Schannel and SSH uses Windows CNG, so there is no dependency on OpenSSL.
# The DLL uses the static C runtime (/MT), so it doesn't need the Visual C++ redistributable.

param(
    [Parameter(Mandatory = $true)][string]$CurlSource,
    [Parameter(Mandatory = $true)][string]$Libssh2Source,
    [string]$BuildDir = (Join-Path $env:TEMP "novac-curl-build"),
    [string]$Generator = "Visual Studio 18 2026"
)

$ErrorActionPreference = "Stop"
$outputDir = $PSScriptRoot

function Invoke-Checked
{
    param([string]$Exe, [string[]]$Arguments)
    # Windows PowerShell turns anything a native program writes to stderr into an error,
    # so only the exit code decides whether the step failed.
    $ErrorActionPreference = "Continue"
    & $Exe @Arguments 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0)
    {
        throw "'$Exe $($Arguments -join ' ')' failed with exit code $LASTEXITCODE"
    }
}

$platforms = @(
    @{ CMakeArch = "Win32"; Folder = "x86" },
    @{ CMakeArch = "x64"; Folder = "x64" }
)

foreach ($platform in $platforms)
{
    $arch = $platform.CMakeArch
    $libssh2Build = Join-Path $BuildDir "libssh2-$arch"
    $libssh2Install = Join-Path $BuildDir "libssh2-$arch-install"
    $curlBuild = Join-Path $BuildDir "curl-$arch"
    $curlInstall = Join-Path $BuildDir "curl-$arch-install"

    # ---- libssh2, static library with the Windows CNG crypto backend ----
    Invoke-Checked cmake @(
        "-S", $Libssh2Source, "-B", $libssh2Build, "-G", $Generator, "-A", $arch,
        "-DCMAKE_POLICY_DEFAULT_CMP0091=NEW",
        "-DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded",
        "-DCMAKE_INSTALL_PREFIX=$libssh2Install",
        "-DBUILD_SHARED_LIBS=OFF",
        "-DBUILD_STATIC_LIBS=ON",
        "-DCRYPTO_BACKEND=WinCNG",
        "-DENABLE_ZLIB_COMPRESSION=OFF",
        "-DBUILD_EXAMPLES=OFF",
        "-DBUILD_TESTING=OFF")
    Invoke-Checked cmake @("--build", $libssh2Build, "--config", "Release", "--parallel")
    Invoke-Checked cmake @("--install", $libssh2Build, "--config", "Release")

    # ---- libcurl, DLL with Schannel and libssh2 ----
    Invoke-Checked cmake @(
        "-S", $CurlSource, "-B", $curlBuild, "-G", $Generator, "-A", $arch,
        "-DCMAKE_POLICY_DEFAULT_CMP0091=NEW",
        "-DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded",
        "-DCMAKE_INSTALL_PREFIX=$curlInstall",
        "-DCMAKE_PREFIX_PATH=$libssh2Install",
        "-DLIBSSH2_INCLUDE_DIR=$libssh2Install/include",
        "-DLIBSSH2_LIBRARY=$libssh2Install/lib/libssh2.lib",
        "-DCMAKE_SHARED_LINKER_FLAGS=bcrypt.lib crypt32.lib ws2_32.lib",
        "-DBUILD_SHARED_LIBS=ON",
        "-DBUILD_STATIC_LIBS=OFF",
        "-DBUILD_CURL_EXE=ON",
        "-DBUILD_TESTING=OFF",
        "-DBUILD_LIBCURL_DOCS=OFF",
        "-DBUILD_MISC_DOCS=OFF",
        "-DENABLE_CURL_MANUAL=OFF",
        "-DCURL_STATIC_CRT=ON",
        "-DCURL_USE_SCHANNEL=ON",
        "-DCURL_USE_OPENSSL=OFF",
        "-DCURL_USE_LIBSSH2=ON",
        "-DCURL_USE_LIBSSH=OFF",
        "-DCURL_USE_LIBPSL=OFF",
        "-DCURL_ZLIB=OFF",
        "-DCURL_BROTLI=OFF",
        "-DCURL_ZSTD=OFF",
        "-DUSE_NGHTTP2=OFF",
        "-DUSE_LIBIDN2=OFF",
        "-DCURL_DISABLE_LDAP=ON")
    Invoke-Checked cmake @("--build", $curlBuild, "--config", "Release", "--parallel")
    Invoke-Checked cmake @("--install", $curlBuild, "--config", "Release")

    # ---- Copy the result into External/curl ----
    $platformDir = Join-Path $outputDir $platform.Folder
    New-Item -ItemType Directory -Force (Join-Path $platformDir "bin") | Out-Null
    New-Item -ItemType Directory -Force (Join-Path $platformDir "lib") | Out-Null
    Copy-Item (Join-Path $curlInstall "bin/libcurl.dll") (Join-Path $platformDir "bin") -Force
    Copy-Item (Join-Path $curlInstall "lib/libcurl_imp.lib") (Join-Path $platformDir "lib") -Force

    $includeDir = Join-Path $outputDir "include"
    if (Test-Path $includeDir)
    {
        Remove-Item -Recurse -Force $includeDir
    }
    Copy-Item -Recurse (Join-Path $curlInstall "include") $includeDir

    Write-Host "Built $arch`:"
    & (Join-Path $curlInstall "bin/curl.exe") --version
}

Copy-Item (Join-Path $CurlSource "COPYING") (Join-Path $outputDir "COPYING-curl.txt") -Force
Copy-Item (Join-Path $Libssh2Source "COPYING") (Join-Path $outputDir "COPYING-libssh2.txt") -Force
