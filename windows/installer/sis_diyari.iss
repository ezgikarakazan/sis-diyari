; Packs the Windows build into one setup file. Run from the project root:
; iscc windows\installer\sis_diyari.iss
[Setup]
AppId={{6E0C2C5A-7B0E-4C56-9A55-51D15D1A2126}
AppName=Sis Diyarı
AppVersion=1.0.0
AppPublisher=Ezgi Karakazan
DefaultDirName={autopf}\Sis Diyari
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\build\installer
OutputBaseFilename=sis-diyari-windows-setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\sis_diyari.exe
WizardStyle=modern

[Languages]
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Sis Diyarı"; Filename: "{app}\sis_diyari.exe"
Name: "{autodesktop}\Sis Diyarı"; Filename: "{app}\sis_diyari.exe"

[Run]
Filename: "{app}\sis_diyari.exe"; Description: "{cm:LaunchProgram,Sis Diyarı}"; Flags: nowait postinstall skipifsilent
