#!/bin/sh
# Linux build; on Windows the csc.exe of .NET Framework or Visual Studio takes the same options.
cd "$(dirname "$0")"; mkdir -p bin
CSC="dotnet $(ls -d /usr/lib/dotnet/sdk/*/Roslyn/bincore/csc.dll | tail -1)"; R=/usr/lib/mono/4.5
REFS="-r:$R/mscorlib.dll -r:$R/System.dll -r:$R/System.Core.dll -r:$R/System.Drawing.dll -r:$R/System.Windows.Forms.dll"
OPT="-nologo -noconfig -nostdlib+ -langversion:7.3 -o+ -platform:anycpu -target:winexe -win32manifest:app.manifest"
$CSC $OPT $REFS -main:StoneshardCoop.Window -out:bin/StoneshardCoopLauncher.exe Core.cs Engine.cs Window.cs
$CSC $OPT $REFS -main:StoneshardCoop.ReleaseWindow -out:bin/MakeRelease.exe Core.cs Engine.cs MakeRelease.cs
