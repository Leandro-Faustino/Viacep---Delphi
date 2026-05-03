unit ViaCEP.Tests.Infra.FirebirdFixture;

interface

uses
  FireDAC.Comp.Client;

type
  TFirebirdFixture = class
  private
    FConnection: TFDConnection;
    FDatabase: string;
  public
    constructor Create;
    destructor Destroy; override;
    property Connection: TFDConnection read FConnection;
    property Database: string read FDatabase;
  end;

implementation

uses
  System.SysUtils,
  System.IOUtils;

constructor TFirebirdFixture.Create;
begin
  inherited Create;
  FDatabase := TPath.Combine(TPath.GetTempPath, TGUID.NewGuid.ToString + '.fdb');
  FConnection := TFDConnection.Create(nil);
  FConnection.DriverName := 'FB';
  FConnection.Params.Values['Database'] := FDatabase;
  FConnection.Params.Values['User_Name'] := 'SYSDBA';
  FConnection.Params.Values['Password'] := 'masterkey';
  FConnection.Params.Values['CharacterSet'] := 'UTF8';
  FConnection.Params.Values['Protocol'] := 'Local';
  FConnection.Params.Values['CreateDatabase'] := 'Yes';
  FConnection.LoginPrompt := False;
  FConnection.Connected := True;
end;

destructor TFirebirdFixture.Destroy;
begin
  FConnection.Free;
  if TFile.Exists(FDatabase) then
    TFile.Delete(FDatabase);
  inherited Destroy;
end;

end.
