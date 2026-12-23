#ifndef QdbIs64bit
#error "QdbIs64bit should be defined"
#endif

#ifndef QdbVersion
#error "QdbVersion should be defined"
#endif

#ifndef QdbSetupBaseName
#if QdbIs64bit == "1"
#define QdbSetupBaseName "qdb-windows-64bit-setup"
#else
#define QdbSetupBaseName "qdb-windows-32bit-setup"
#endif
#endif

#ifndef QdbOutputDir
#define QdbOutputDir "qdb"
#endif

#if QdbIs64bit == "1"
#define MyAppName "quasardb 64-bit"
#else
#define MyAppName "quasardb 32-bit"
#endif

#define MyAppPublisher "quasardb SAS"
#define MyAppURL "https://www.quasardb.net/"

[Setup]
; NOTE: The value of AppId uniquely identifies this application.
; Do not use the same AppId value in installers for other applications.
; (To generate a new GUID, click Tools | Generate GUID inside the IDE.)
;AppVerName={#MyAppName} {#QdbVersion}
AppCopyright=Copyright (c) 2009-2024, quasardb SAS. All rights reserved.
AppId={{20FBA2FC-C0A4-4080-AAF1-151F170BC532}
AppName={#MyAppName}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
AppVersion={#QdbVersion}
Compression=lzma
DefaultDirName={pf}\quasardb
DefaultGroupName=quasardb
DisableDirPage=no
LicenseFile={#QdbOutputDir}\share\doc\qdb\LICENSE.txt
OutputBaseFilename={#QdbSetupBaseName}
OutputDir=.
SolidCompression=yes
WizardImageFile=WizardImage.bmp
WizardSmallImageFile=WizardSmallImage.bmp

#if QdbIs64bit == "1"
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
#endif

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Types]
Name: full;   Description: "Full installation"
Name: server; Description: "Server installation"
Name: client; Description: "Client installation"
Name: custom; Description: "Custom installation"; Flags: iscustom

[Components]
Name: qdbd;   Description: "Server (qdbd)";                   Types: full server;
Name: utils;  Description: "Utilities (qdbsh...)";            Types: full client;
Name: api;    Description: "C API (qdb_api.dll)";             Types: full client;
Name: doc;    Description: "Documentation";                   Types: full server client;
Name: rest;  Description: "REST API (qdb_rest)";  Types: full server;

[Dirs]
Components: qdbd;     Name: "{app}\share\qdb";      Flags: uninsneveruninstall
Components: qdbd;     Name: "{app}\conf";           Flags: uninsneveruninstall
Components: qdbd;     Name: "{code:GetQdbDir|log}"; Flags: uninsneveruninstall
Components: qdbd;     Name: "{code:GetQdbDir|db}";  Flags: uninsneveruninstall
Components: rest; Name: "{app}\share\qdb";      Flags: uninsneveruninstall
Components: rest; Name: "{app}\conf";           Flags: uninsneveruninstall
Components: rest; Name: "{code:GetQdbDir|log}"; Flags: uninsneveruninstall

[Files]
Components: api;      Source: "{#QdbOutputDir}\bin\qdb_api.dll";              DestDir: "{sys}";         Flags: ignoreversion;
Components: qdbd;     Source: "{#QdbOutputDir}\bin\qdb_service.exe";          DestDir: "{app}\bin";     Flags: ignoreversion;
Components: qdbd;     Source: "{#QdbOutputDir}\bin\qdbd.exe";                 DestDir: "{app}\bin";     Flags: ignoreversion;
Components: qdbd;     Source: "{#QdbOutputDir}\bin\qdb_cluster_keygen.exe";   DestDir: "{app}\bin";     Flags: ignoreversion;
Components: qdbd;     Source: "{#QdbOutputDir}\bin\qdb_user_add.exe";         DestDir: "{app}\bin";     Flags: ignoreversion;
Components: utils;    Source: "{#QdbOutputDir}\bin\qdb_max_conn.exe";         DestDir: "{app}\bin";     Flags: ignoreversion;
Components: utils;    Source: "{#QdbOutputDir}\bin\qdbsh.exe";                DestDir: "{app}\bin";     Flags: ignoreversion;
Components: utils;    Source: "{#QdbOutputDir}\bin\qdb_csv_generator.exe";    DestDir: "{app}\bin";     Flags: ignoreversion;
Components: utils;    Source: "{#QdbOutputDir}\bin\qdb_export.exe";           DestDir: "{app}\bin";     Flags: ignoreversion;
Components: utils;    Source: "{#QdbOutputDir}\bin\qdb_import.exe";           DestDir: "{app}\bin";     Flags: ignoreversion;
Components: doc;      Source: "{#QdbOutputDir}\share\doc\qdb\*";              DestDir: "{app}\doc";     Flags: recursesubdirs;
; Server installations can select REST without the system-wide C API.
Components: rest;     Source: "{#QdbOutputDir}\bin\qdb_api.dll";              DestDir: "{app}\bin";     Flags: ignoreversion;
Components: rest;     Source: "{#QdbOutputDir}\bin\duckdb.dll";               DestDir: "{app}\bin";     Flags: ignoreversion;
Components: rest;     Source: "{#QdbOutputDir}\bin\qdb_rest.exe";             DestDir: "{app}\bin";     Flags: ignoreversion;
Components: rest;     Source: "{#QdbOutputDir}\bin\qdb_rest_service.exe";     DestDir: "{app}\bin";     Flags: ignoreversion;
Components: rest;     Source: "scripts\qdb_rest_service.xml";                DestDir: "{app}\bin";     Flags: ignoreversion; AfterInstall: ConfigureRestService()
Components: rest;     Source: "scripts\WinSW-LICENSE.txt";                   DestDir: "{app}\doc";     Flags: ignoreversion;
Components: rest;     Source: "{#QdbOutputDir}\etc\qdb_rest.yaml";            DestDir: "{app}\conf";    Flags: onlyifdoesntexist uninsneveruninstall;

[Run]
Components: qdbd; StatusMsg: "Backing up cluster users";          Filename: "cmd"; Parameters: "/c ""copy /Y ""{app}\conf\users.conf"" ""{app}\conf\users.conf.bak""";  Check: FileExists(ExpandConstant('{app}\conf\users.conf')); Flags: runascurrentuser runhidden

Components: qdbd;  StatusMsg: "Generating cluster key";         Filename: "{app}\bin\qdb_cluster_keygen.exe"; Parameters: "-p ""{app}\share\qdb\cluster_public.key"" -s ""{app}\conf\cluster_private.key"""; Check: not FileExists(ExpandConstant('{app}\share\qdb\cluster_public.key')); Flags: runascurrentuser runhidden

Components: qdbd;     StatusMsg: "Install Server";              Filename: "{app}\bin\qdb_service.exe";        Parameters: "/install"; BeforeInstall: AddUsers(); Flags: runascurrentuser runhidden

; The SIDs identify LocalService and Administrators on every Windows locale.
Components: qdbd or rest;  StatusMsg: "Grant access to conf directory"; Filename: "{sys}\icacls.exe";  Parameters: """{app}\conf"" /grant:r *S-1-5-19:(OI)(CI)RX";  Flags: runascurrentuser runhidden
Components: qdbd or rest;  StatusMsg: "Grant access to conf directory"; Filename: "{sys}\icacls.exe";  Parameters: """{app}\conf"" /grant:r *S-1-5-32-544:(OI)(CI)F"; Flags: runascurrentuser runhidden
Components: qdbd or rest;  StatusMsg: "Secure conf directory";          Filename: "{sys}\icacls.exe";  Parameters: """{app}\conf"" /inheritance:r";                    Flags: runascurrentuser runhidden

Components: qdbd or rest;  StatusMsg: "Grant access to log directory";  Filename: "{sys}\icacls.exe";  Parameters: """{code:GetQdbDir|log}"" /grant:r *S-1-5-19:(OI)(CI)F";      Flags: runascurrentuser runhidden
Components: qdbd;  StatusMsg: "Grant access to db directory";   Filename: "{sys}\icacls.exe";  Parameters: """{code:GetQdbDir|db}""  /grant:r LocalService:(OI)(CI)F";      Flags: runascurrentuser runhidden

Components: qdbd;  StatusMsg: "Backup license";       Filename: "cmd"; Parameters: "/c ""move /Y ""{code:GetQdbLicenseFileDestination}"" ""{code:GetQdbLicenseFileDestination}.bak"" """; Check: ShouldCopyNewLicense();      Flags: runascurrentuser runhidden
Components: qdbd;  StatusMsg: "Install license";      Filename: "cmd"; Parameters: "/c ""copy /Y ""{code:GetQdbLicenseFileSource}""      ""{code:GetQdbLicenseFileDestination}""     """; Check: ShouldCopyNewLicense();      Flags: runascurrentuser runhidden
 
Components: qdbd;  StatusMsg: "Backup Server Configuration"; Filename: "cmd"; Parameters: "/c ""move /Y ""{app}\conf\qdbd.conf"" ""{app}\conf\qdbd.conf.bak"" "" "; Check: FileExists(ExpandConstant('{app}\conf\qdbd.conf'));  Flags: runascurrentuser runhidden
Components: qdbd;  StatusMsg: "Create Server Configuration"; Filename: "cmd"; Parameters: "/c "" ""{app}\bin\qdbd.exe"" --gen-config {code:GetQdbSecurityOption} --rocksdb-max-open-files=65536 ""--log-directory={code:GetQdbDir|log}"" ""--rocksdb-root={code:GetQdbDir|db}"" ""--license-file={code:GetQdbLicenseFileToSet}"" > ""{app}\conf\qdbd.conf"" "" "; Flags: runascurrentuser runhidden

Components: qdbd;  StatusMsg: "Start Server";                Filename: "sc.exe"; Parameters: "start qdbd";      Flags: runhidden

[UninstallRun]
Components: qdbd;     StatusMsg: "Stop Server";     Filename: "sc.exe"; Parameters: "stop qdbd";                              Flags: runhidden
Components: qdbd;     StatusMsg: "Remove Server";   Filename: "{app}\bin\qdb_service.exe";            Parameters: "/remove";  Flags: runascurrentuser runhidden

[Registry]
Components: qdbd;     Root: HKLM; Subkey: "SYSTEM\CurrentControlSet\Services\qdbd";       ValueType: string; ValueName: "ConfigFile"; ValueData: "{app}\conf\qdbd.conf"

[Icons]
Components: utils;  Name: "{group}\quasardb shell"; Filename: "{app}\bin\qdbsh.exe"
Name: "{group}\{cm:ProgramOnTheWeb,{#MyAppName}}"; Filename: "{#MyAppURL}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"

[Code]
var
  QdbDirPage: TInputDirWizardPage;
  QdbLicensePage: TInputFileWizardPage;
  
  QdbAddUserPage: TInputQueryWizardPage;
  AddUserPageID: Integer;
  
  QdbSecurityPage: TInputOptionWizardPage;
  { GetCustomSetupExitCode must report failures even when Setup catches a post-install exception. }
  RestStartFailed: Boolean;
  { DeinitializeSetup runs even when a failed file copy skips ssPostInstall. }
  RestartRestOnRollback: Boolean;

function GetQdbDir(Param: string): string;
begin
  Case Param of
    'db':  Result := QdbDirPage.Values[0];
    'log': Result := QdbDirPage.Values[1];
  end
end;

function GetQdbLicenseFileSource(Param: string) : string;
begin
  Result := QdbLicensePage.Values[0]
end;

function GetQdbLicenseFileDestination(Param: string) : string;
begin
  if QdbLicensePage.Values[0] <> '' then
    Result := ExpandConstant('{app}\conf\qdb_license.txt')
  else
    Result := '';
end;

function GetQdbLicenseFileToSet(Param: string) : string;
begin
  if GetQdbLicenseFileDestination('') = '' then
    Result := ' ' {<- HACK: the command line flag --license-file cannot be empty}
  else
    Result := GetQdbLicenseFileDestination('');
end;

function ShouldCopyNewLicense() : boolean;
begin
  Result := (GetQdbLicenseFileSource('') <> '') and (GetQdbLicenseFileSource('') <> GetPreviousData('LicenseFile', ''));
end;

function SetSecurity() : string;
begin
  if QdbSecurityPage.Values[0] = True then
    Result := 'True'
  else
    Result := 'False'
end;

function GetSecurity() : boolean;
begin
  if GetPreviousData('SecurityEnabled', 'False') = 'False' then
    Result := False
  else
    Result := True
end;

function IsSecurityEnabled() : boolean;
begin
  Result := QdbSecurityPage.Values[0];
end;

function GetQdbSecurityOption(Param: string) : string;
begin
  if IsSecurityEnabled() = true then
  begin
    Result := '--security=true';
    Result := Result + ' --user-list="' + ExpandConstant('{app}\conf\users.conf') + '"';
    Result := Result + ' --cluster-private-file="' + ExpandConstant('{app}\conf\cluster_private.key') + '"';
  end
  else
    Result := '--security=false';
end;

function ShouldSkipPage(PageID: Integer): Boolean;
begin
  Result := False;
  if PageID = AddUserPageID then
    Result := not IsSecurityEnabled();
end;

procedure InitializeWizard;
begin
  QdbLicensePage := CreateInputFilePage(wpSelectDir, 'License file', 'Do you have a license file?', 'Select a quasardb license file. Leave the box empty for Community Edition.');
  QdbLicensePage.Add('Location of quasardb license:', 'Text files|*.txt|All files|*.*', '.txt');
  
  QdbDirPage := CreateInputDirPage(wpSelectDir, 'Data directories', 'Where to store quasardb files?', 'Select the directories in which quasardb data will be stored, then click Next.', False, 'New Folder');
  QdbDirPage.Add('Database files');
  QdbDirPage.Add('Log files');

  QdbAddUserPage := CreateInputQueryPage(wpSelectDir, 'Add user', 'Would you like to add a user?', 'Please specify the name of the user you would like to add.');
  QdbAddUserPage.Add('Name', False);
  AddUserPageID := QdbAddUserPage.ID;

  QdbSecurityPage := CreateInputOptionPage(wpSelectDir, 'Security', 'Do you want to enable security?', 'If you want to enable security, please check the box below, then click Next.', False, False)
  QdbSecurityPage.Add('Enable security')
end;

procedure RegisterPreviousData(PreviousDataKey: Integer);
var
  uid: Integer;
begin
  SetPreviousData(PreviousDataKey, 'DbDir', QdbDirPage.Values[0]);
  SetPreviousData(PreviousDataKey, 'LogDir', QdbDirPage.Values[1]);
  SetPreviousData(PreviousDataKey, 'LicenseFile', GetQdbLicenseFileDestination(''));
  { Only a server install rewrites qdbd.conf. Keep its security setting
    across custom upgrades that leave the server in place. }
  if IsComponentSelected('qdbd') then
    SetPreviousData(PreviousDataKey, 'SecurityEnabled', SetSecurity())
  else
    SetPreviousData(PreviousDataKey, 'SecurityEnabled', GetPreviousData('SecurityEnabled', 'False'));
  SetPreviousData(PreviousDataKey, 'Username', QdbAddUserPage.Values[0]);
  
  uid := StrToInt(GetPreviousData('UID', IntToStr(10))) + 1;
  SetPreviousData(PreviousDataKey, 'UID', IntToStr(uid));
end;

function NextButtonClick(CurPageID: Integer): boolean;
begin
  if CurPageID = wpSelectDir then
  begin
    QdbLicensePage.Values[0] := GetPreviousData('LicenseFile', '');
    QdbDirPage.Values[0] := GetPreviousData('DbDir', ExpandConstant('{app}\db'));
    QdbDirPage.Values[1] := GetPreviousData('LogDir', ExpandConstant('{app}\log'));
    QdbSecurityPage.Values[0] := GetSecurity();
    QdbAddUserPage.Values[0] := GetPreviousData('Username', ExpandConstant('{username}'));
  end;

  Result := True;
end;

function UpdateReadyMemo(Space, NewLine, MemoUserInfoInfo, MemoDirInfo, MemoTypeInfo,
  MemoComponentsInfo, MemoGroupInfo, MemoTasksInfo: string): string;
var
  S: string;
begin
  S := MemoDirInfo + NewLine + NewLine;

  S := S + 'License' + NewLine;
  if QdbLicensePage.Values[0] = '' then
  begin
    S := S + Space + 'Community Edition' + NewLine + NewLine;
  end
  else
  begin
    S := S + Space + QdbLicensePage.Values[0] + NewLine + NewLine;
  end;

  S := S + 'Database location' + NewLine;
  S := S + Space + QdbDirPage.Values[0] + NewLine + NewLine;
  S := S + 'Log files location' + NewLine;
  S := S + Space + QdbDirPage.Values[1] + NewLine + NewLine;

  S := S + MemoComponentsInfo + NewLine + NewLine;
  S := S + MemoGroupInfo;
  Result := S;
end;

function LocalServerInstalled(): Boolean;
var
  ConfigFile: String;
begin
  Result := RegQueryStringValue(HKLM, 'SYSTEM\CurrentControlSet\Services\qdbd', 'ConfigFile', ConfigFile)
    and (CompareText(ConfigFile, ExpandConstant('{app}\conf\qdbd.conf')) = 0);
end;

{ WinSW reads the XML next to its executable. Pass the local cluster keys
  as flags so upgrades leave the operator's REST YAML intact. }
procedure ConfigureRestService();
var
  FileName, Xml, LogDir: String;
  Template: AnsiString;
  LocalServer, UseClusterKeys: Boolean;
begin
  FileName := ExpandConstant('{app}\bin\qdb_rest_service.xml');
  if not LoadStringFromFile(FileName, Template) then
    RaiseException('Cannot read ' + FileName);
  Xml := Template;
  LogDir := GetQdbDir('log');
  StringChangeEx(LogDir, '&', '&amp;', True);
  if StringChangeEx(Xml, '<logpath>%BASE%</logpath>', '<logpath>' + LogDir + '</logpath>', True) <> 1 then
    RaiseException('Missing or duplicate log path in ' + FileName);

  { A REST-only upgrade replaces the XML but leaves qdbd and its keys
    untouched. Only reuse credentials from this installation. }
  if IsComponentSelected('qdbd') then
  begin
    LocalServer := True;
    UseClusterKeys := IsSecurityEnabled();
  end
  else
  begin
    LocalServer := LocalServerInstalled();
    UseClusterKeys := LocalServer and GetSecurity()
      and FileExists(ExpandConstant('{app}\conf\qdb_rest_private.key'))
      and FileExists(ExpandConstant('{app}\share\qdb\cluster_public.key'));
  end;
  if LocalServer then
    StringChangeEx(Xml, '</service>', '<depend>qdbd</depend></service>', True);
  if UseClusterKeys then
    StringChangeEx(Xml, '</arguments>',
      ' --cluster-public-key-file "%BASE%\..\share\qdb\cluster_public.key"' +
      ' --cluster-user-security-file "%BASE%\..\conf\qdb_rest_private.key"</arguments>', True);
  if not SaveStringsToUTF8File(FileName, [Xml], False) then
    RaiseException('Cannot write ' + FileName);
end;

function RestServicePath(): String;
begin
  Result := ExpandConstant('{app}\bin\qdb_rest_service.exe');
end;

function RestRegistered(): Boolean;
var
  Image: String;
begin
  Result := RegQueryStringValue(HKLM, 'SYSTEM\CurrentControlSet\Services\qdb_rest', 'ImagePath', Image);
  if Result and (CompareText(RemoveQuotes(Image), RestServicePath()) <> 0) then
    RaiseException('Another installation owns the qdb_rest service: ' + Image);
end;

procedure RunWinSW(Wrapper, Command: String);
var
  Code: Integer;
begin
  if not Exec(Wrapper, Command, '', SW_HIDE, ewWaitUntilTerminated, Code) or (Code <> 0) then
    RaiseException('WinSW ' + Command + ' failed (error ' + IntToStr(Code) + ').');
end;

function RestServiceRunning(): Boolean;
var
  Locator, Services, Service, Properties, State: Variant;
begin
  Locator := CreateOleObject('WbemScripting.SWbemLocator');
  Services := Locator.ConnectServer('.', 'root\cimv2');
  Service := Services.Get('Win32_Service.Name="qdb_rest"');
  Properties := Service.Properties_;
  State := Properties.Item('State');
  Result := State.Value = 'Running';
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if not IsComponentSelected('rest') then
    Exit;

  if (CurStep = ssInstall) and RestRegistered() then
  begin
    { The old Go service and WinSW share a service ID. Stop either with
      the bundled wrapper before Setup replaces the installed executable. }
    ExtractTemporaryFile('qdb_rest_service.exe');
    ExtractTemporaryFile('qdb_rest_service.xml');
    RestartRestOnRollback := RestServiceRunning();
    RunWinSW(ExpandConstant('{tmp}\qdb_rest_service.exe'), 'stopwait');
  end;

  if CurStep = ssPostInstall then
  begin
    { WinSW applies the account and dependency at registration. Keep the
      old registration until Setup has copied the new files. }
    RestartRestOnRollback := False;
    RestStartFailed := True;
    if RestRegistered() then
      RunWinSW(RestServicePath(), 'uninstall');
    RunWinSW(RestServicePath(), 'install');
    RunWinSW(RestServicePath(), 'start');
    RestStartFailed := False;
  end;
end;

procedure DeinitializeSetup();
var
  Code: Integer;
begin
  if not RestartRestOnRollback then
    Exit;

  { Setup rolls back files but cannot undo stopwait. Ask Windows to
    start the registered service so the old Go wrapper works too. }
  try
    if RestRegistered() and FileExists(RestServicePath()) then
      if not Exec(ExpandConstant('{sys}\sc.exe'), 'start qdb_rest', '', SW_HIDE,
                  ewWaitUntilTerminated, Code) or (Code <> 0) then
        Log('Cannot restart qdb_rest after rollback (error ' + IntToStr(Code) + ').');
  except
    Log('Cannot restart qdb_rest after rollback: ' + GetExceptionMessage());
  end;
end;

function GetCustomSetupExitCode(): Integer;
begin
  Result := Ord(RestStartFailed);
end;

procedure CurUninstallStepChanged(CurStep: TUninstallStep);
begin
  if CurStep <> usUninstall then
    Exit;
  if not FileExists(RestServicePath()) then
    Exit;
  if RestRegistered() then
  begin
    RunWinSW(RestServicePath(), 'stopwait');
    RunWinSW(RestServicePath(), 'uninstall');
  end;
end;

function HasValue(const FileName, TagName: string): Boolean;
var
  I: Integer;
  Tag: string;
  Line: string;
  TagPos: Integer;
  FileLines: TStringList;
begin
  Result := False;
  FileLines := TStringList.Create;
  try
    Tag := '"' + TagName + '"';
    FileLines.LoadFromFile(FileName);
    for I := 0 to FileLines.Count - 1 do
    begin
      Line := FileLines[I];
      TagPos := Pos(Tag, Line);
      if TagPos > 0 then
      begin
        Result := True;
        Break;
      end;
    end;
  finally
    FileLines.Free;
  end;
end;

procedure EnsureUser(Username: String; uid: Integer);
var
  ResultCode: Integer;
  ConfDir: String;
  UsersFile: String;
  UserPrivateKeyFile: String;
  Params: String;
begin
  ConfDir :=  ExpandConstant('{app}\conf\');
  UsersFile := ConfDir + 'users.conf';
  if FileExists(UsersFile) and HasValue(UsersFile, Username) then
    Exit;
  UsersFile := '"' + UsersFile + '"';
  UserPrivateKeyFile := '"' + ConfDir + Username + '_private.key"';
  Params := '-u "' + Username + '" --uid=' + IntToStr(uid) + ' --superuser=0 --privileges=16894 -p ' + UsersFile + ' -s ' + UserPrivateKeyFile;
  if not Exec(ExpandConstant('{app}\bin\qdb_user_add.exe'), Params, '', SW_HIDE, ewWaitUntilTerminated, ResultCode)
     or (ResultCode <> 0) then
    RaiseException('Cannot create cluster user ' + Username + ' (error ' + IntToStr(ResultCode) + ').');
end;

procedure AddUsers();
begin
  if not IsSecurityEnabled() then
    Exit;
  if IsComponentSelected('utils') then
    EnsureUser('qdbsh', 3);
  if IsComponentSelected('rest') then
  begin
    EnsureUser('qdb_rest', 4);
    if not FileExists(ExpandConstant('{app}\conf\qdb_rest_private.key')) then
      RaiseException('Missing REST user security file qdb_rest_private.key');
  end;
  EnsureUser(QdbAddUserPage.Values[0], StrToInt(GetPreviousData('UID', '10')));
end;
