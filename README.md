# NOVACProgram
This program works together with the NOVAC Scanning DOAS system (Scanning Dualbeam miniature Differential Optical Absorption Spectroscopy system).


## SpectralEvaluation
Building the NovacProgram also requires the repository SpectralEvaluation, which contains shared components between the NovacProgram, NovacPPP and MobileDOAS. This repo is added using the feature _submodule_ in git which pins the code to a specific commit in SpectralEvaluation.

When cloning NOVACProgram, also run:

git submodule init

git submodule update

to checkout the correct commit of SpectralEvaluation to the working directory.

## Building

The solution is named _NovacMasterProgram.sln_ and is built with **Visual Studio 2026** (Community Edition works), using the **v145** platform toolset. Install the "Desktop development with C++" workload together with the optional **C++ MFC** component for the latest build tools, since the program links MFC statically.

From a Visual Studio 2026 Developer Command Prompt:

```
msbuild NovacMasterProgram.sln /m /p:Configuration=Release /p:Platform=x86
msbuild NovacMasterProgram.sln /m /p:Configuration=Release /p:Platform=x64
```

### Platforms

All four configurations (Release and Debug, x86 and x64) build, and CI builds all of them on every push. The program is released as **32-bit (x86)**.

The SFTP upload uses libcurl from `External/curl`, which has a DLL for each platform. The build copies the right `libcurl.dll` next to `NovacProgram.exe`. See `External/curl/Readme.txt` for how it was built and how to update it.
