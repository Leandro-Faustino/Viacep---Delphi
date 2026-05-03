unit ViaCEP.Infra.HttpGateway;

interface

uses
  ViaCEP.Domain.Entities,
  ViaCEP.Domain.Interfaces;

type
  TCepHttpGateway = class(TInterfacedObject, ICepGateway)
  private
    FLastLog: string;
  public
    function BuscarEndereco(const ACep: string; out AEndereco: TEndereco): Boolean;
    function GetLastLog: string;
  end;

implementation

uses
  System.JSON,
  System.Net.HttpClient,
  System.SysUtils,
  ViaCEP.Infra.JsonMapper;

function TCepHttpGateway.BuscarEndereco(const ACep: string; out AEndereco: TEndereco): Boolean;
var
  LClient: THTTPClient;
  LResponse: IHTTPResponse;
  LJson: TJSONObject;
  LErro: Boolean;
  LContent: string;
  LUrl: string;
begin
  AEndereco := Default(TEndereco);
  Result := False;
  FLastLog := '';

  LClient := THTTPClient.Create;
  try
    LUrl := Format('https://viacep.com.br/ws/%s/json/', [ACep]);
    FLastLog := 'ViaCEP request: ' + LUrl;
    LResponse := LClient.Get(LUrl);
    LContent := LResponse.ContentAsString(TEncoding.UTF8);
    FLastLog := FLastLog + sLineBreak +
      Format('ViaCEP status: %d %s', [LResponse.StatusCode, LResponse.StatusText]) +
      sLineBreak + 'ViaCEP response:' + sLineBreak + LContent;

    if LResponse.StatusCode <> 200 then
      Exit(False);

    LJson := TJSONObject.ParseJSONValue(LContent) as TJSONObject;
    try
      if not Assigned(LJson) then
        Exit(False);

      LErro := False;
      LJson.TryGetValue<Boolean>('erro', LErro);
      if LErro then
        Exit(False);

      AEndereco := TCepJsonMapper.FromJson(LJson);
      Result := not AEndereco.IsEmpty;
    finally
      LJson.Free;
    end;
  finally
    LClient.Free;
  end;
end;

function TCepHttpGateway.GetLastLog: string;
begin
  Result := FLastLog;
end;

end.
