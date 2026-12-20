This is libcurl 8.24.0 with libssh2 1.11.1, built for Windows with Visual Studio 2026 (toolset v145).
NovacProgram uses it for the SFTP upload of data to the NOVAC server (communication/SFTPCom.cpp).

Sources, both with good signatures from Daniel Stenberg (key 27EDEAF22F3ABCEB50DB9A125CC908FDB71E12C2):
    https://curl.se/download/curl-8.24.0.tar.xz
        SHA-256 fc2186817a3966cc99567da5d7284bcd5ed0538d654a634f666ebeeeebe4b174
    https://libssh2.org/download/libssh2-1.11.1.tar.xz
        SHA-256 9954cb54c4f548198a7cbebad248bdc87dd64bd26185708a294b2b50771e3769

Contents:
    include/        The curl headers (the same for both platforms).
    x86/bin, x64/bin    libcurl.dll. The build copies it next to NovacProgram.exe.
    x86/lib, x64/lib    libcurl_imp.lib, the import library to link against.
    BuildCurl.ps1   The script that built the files above. Run it again to update curl.

libcurl.dll has libssh2 linked in statically, uses Schannel for TLS and Windows CNG for SSH,
and uses the static C runtime. It depends only on DLLs that are part of Windows.

The licences are in COPYING-curl.txt and COPYING-libssh2.txt.
