; Inno Setup 6 installer script for Project Shinbun (Windows x64)
; Packages PyInstaller --onedir output from dist\Project-Shinbun\ into a per-user setup executable.

#ifndef AppVersion
  #define AppVersion "0.5.2"
#endif

#ifndef AppVersionQuad
  #define AppVersionQuad "0.5.2.0"
#endif

#ifndef OutputBaseName
  #define OutputBaseName "Project-Shinbun-dev-windows-x64-setup"
#endif

#define AppName "Project Shinbun"
#define AppExeName "Project-Shinbun.exe"
#define AppPublisher "Project Shinbun"
#define AppURL "https://github.com/cobjams/project-shinbun"

[Setup]
AppId={{8E9F4A7D-3C2B-4F1E-9A5D-6B7C8D9E0F1A}}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
AppPublisherURL={#AppURL}
AppSupportURL={#AppURL}/issues
AppUpdatesURL={#AppURL}/releases
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
LicenseFile=..\LICENSE
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename={#OutputBaseName}
SetupIconFile=icons\shinbun_icon.ico
UninstallDisplayIcon={app}\{#AppExeName}
UninstallDisplayName={#AppName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
VersionInfoVersion={#AppVersionQuad}
VersionInfoCompany={#AppPublisher}
VersionInfoDescription={#AppName} Setup
VersionInfoProductName={#AppName}
VersionInfoProductVersion={#AppVersion}
VersionInfoCopyright=MIT License - Copyright (c) 2026 cobjams

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\dist\Project-Shinbun\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(AppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
