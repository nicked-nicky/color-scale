; color-scale Windows installer wizard (Inno Setup 6)
; Built and attached to GitHub Releases by .github/workflows/release.yml

#ifndef AppVersion
  #define AppVersion "1.2.0"
#endif

#define AppName "Color Scale"
#define AppExeName "color-scale.exe"
#define AppDirName "color-scale"

[Setup]
AppId={{FF9AEB36-0DA2-40F1-9833-E733B950DD98}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=nicked-nicky
AppPublisherURL=https://github.com/nicked-nicky/color-scale
AppSupportURL=https://github.com/nicked-nicky/color-scale/issues
DefaultDirName={localappdata}\Programs\{#AppDirName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\dist\installer
OutputBaseFilename=color-scale-setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
ChangesEnvironment=yes
UninstallDisplayName={#AppName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "addtopath"; Description: "Add Color Scale to my PATH (so 'color-scale' works in any terminal)"; GroupDescription: "Environment:"

[Files]
Source: "..\dist\color-scale.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{group}\Uninstall {#AppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(AppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[Code]
procedure AddToPath(Param: string);
var
  OrigPath: string;
begin
  if RegQueryStringValue(HKCU, 'Environment', 'Path', OrigPath) then
  begin
    if Pos(';' + Uppercase(Param) + ';', ';' + Uppercase(OrigPath) + ';') = 0 then
      RegWriteExpandStringValue(HKCU, 'Environment', 'Path', OrigPath + ';' + Param);
  end
  else
    RegWriteExpandStringValue(HKCU, 'Environment', 'Path', Param);
end;

procedure RemoveFromPath(Param: string);
var
  OrigPath, NewPath: string;
  Parts: TStringList;
  I: Integer;
begin
  if not RegQueryStringValue(HKCU, 'Environment', 'Path', OrigPath) then
    exit;

  Parts := TStringList.Create;
  try
    Parts.Delimiter := ';';
    Parts.StrictDelimiter := True;
    Parts.DelimitedText := OrigPath;
    NewPath := '';
    for I := 0 to Parts.Count - 1 do
    begin
      if (Parts[I] <> '') and (CompareText(Parts[I], Param) <> 0) then
      begin
        if NewPath <> '' then
          NewPath := NewPath + ';';
        NewPath := NewPath + Parts[I];
      end;
    end;
    if NewPath <> OrigPath then
      RegWriteExpandStringValue(HKCU, 'Environment', 'Path', NewPath);
  finally
    Parts.Free;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('addtopath') then
    AddToPath(ExpandConstant('{app}'));
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    RemoveFromPath(ExpandConstant('{app}'));
end;
