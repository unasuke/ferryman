; Windows インストーラーの定義 (Inno Setup 6)。
;
; 単体では使わない。script/package-windows.sh が exe を建てたあと、次の値を渡して
; ISCC でコンパイルする。相対パスはこのファイルの場所が起点になる。
;
;   Version  表示用の版 (1.2.3 / 1.2.3-rc.1)
;   NumVer   数字だけの版 (1.2.3)。PE のバージョン情報は数字しか持てない
;   SrcExe   同梱する exe
;   OutName  出力ファイル名 (拡張子なし)

[Setup]
; 上書き更新とアンインストールはこの ID で同じアプリかを判定する。変えないこと
AppId=com.unasuke.ferryman
AppName=Ferryman
AppVersion={#Version}
AppPublisher=unasuke
AppPublisherURL=https://github.com/unasuke/ferryman
VersionInfoVersion={#NumVer}
; 管理者権限を求めず、ユーザー単位で %LocalAppData%\Programs に入れる
PrivilegesRequired=lowest
DefaultDirName={autopf}\Ferryman
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\ferryman.exe
LicenseFile=..\LICENSE.txt
OutputDir=..\dist
OutputBaseFilename={#OutName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "ja"; MessagesFile: "compiler:Languages\Japanese.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

; 配布している単体の exe と同じもの。版番号を含まない名前で置き、更新で上書きする
[Files]
Source: "{#SrcExe}"; DestDir: "{app}"; DestName: "ferryman.exe"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Ferryman"; Filename: "{app}\ferryman.exe"
Name: "{autodesktop}\Ferryman"; Filename: "{app}\ferryman.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\ferryman.exe"; Description: "{cm:LaunchProgram,Ferryman}"; Flags: nowait postinstall skipifsilent

; 更新のときは Setup が起動中の ferryman を閉じてくれるが、アンインストーラーは閉じない。
; そのまま進むと「アプリと機能」からは消えるのに exe だけが残るので、終わるまで待つ
[Code]
function IsAppRunning: Boolean;
var
  Exe: String;
begin
  Result := False;
  Exe := ExpandConstant('{app}\ferryman.exe');
  if FileExists(Exe) then
    try
      { 実行中の exe は書き込み用に開けない }
      TFileStream.Create(Exe, fmOpenReadWrite or fmShareDenyNone).Free;
    except
      Result := True;
    end;
end;

function InitializeUninstall: Boolean;
begin
  Result := True;
  while Result and IsAppRunning do
    Result := SuppressibleMsgBox(
      FmtMessage(SetupMessage(msgUninstallAppRunningError), ['Ferryman']),
      mbError, MB_OKCANCEL, IDCANCEL) = IDOK;
end;
