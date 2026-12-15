; ColorScale Windows installer wizard (Inno Setup 6)
; Built and attached to GitHub Releases by .github/workflows/release.yml

#ifndef AppVersion
  #define AppVersion "1.2.0"
#endif

#define AppName "ColorScale"
#define AppExeName "colorscale.exe"

[Setup]
AppId={{8C4A4F6B-6E1E-4A79-9E4D-2C7B8F5A1D3C}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=nicked-nicky
AppPublisherURL=https://github.com/nicked-nicky/color-scale
AppSupportURL=https://github.com/nicked-nicky/color-scale/issues
DefaultDirName={localappdata}\Programs\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\dist\installer
OutputBaseFilename=ColorScale-Setup-{#AppVersion}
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
Name: "addtopath"; Description: "Add ColorScale to my PATH (so 'colorscale' works in any terminal)"; GroupDescription: "Environment:"

[Files]
Source: "..\dist\colorscale.exe"; DestDir: "{app}"; Flags: ignoreversion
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
