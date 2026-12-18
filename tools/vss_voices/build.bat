@echo off
rem vss_voices.exe, 64-bit, with Visual Studio 2022 (C++ workload). The C
rem runtime is linked in (/MT): the exe needs only onnxruntime.dll beside it,
rem which is loaded at run time (no import library needed).
call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
cd /d "%~dp0"
cl /nologo /O2 /EHsc /MT /std:c++17 /Iinc vss_voices.cpp /Fe:vss_voices.exe /link /SUBSYSTEM:CONSOLE
del vss_voices.obj 2>nul
