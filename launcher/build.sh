#!/bin/sh
# Linux build. The references must be the .NET Framework ones (mono 4.5-api), not mono own libraries: those have extra methods that Windows lacks.
cd "$(dirname "$0")"; mkdir -p bin
CSC="dotnet $(ls -d /usr/lib/dotnet/sdk/*/Roslyn/bincore/csc.dll | tail -1)"; R=/usr/lib/mono/4.5-api
REFS="-r:$R/mscorlib.dll -r:$R/System.dll -r:$R/System.Core.dll -r:$R/System.Drawing.dll -r:$R/System.Windows.Forms.dll"
OPT="-nologo -noconfig -nostdlib+ -langversion:7.3 -o+ -platform:anycpu -target:winexe -win32manifest:app.manifest"
$CSC $OPT $REFS -main:StoneshardCoop.Window -out:bin/StoneshardCoopLauncher.exe Core.cs Engine.cs Window.cs
$CSC $OPT $REFS -main:StoneshardCoop.ReleaseWindow -out:bin/MakeRelease.exe Core.cs Engine.cs MakeRelease.cs
