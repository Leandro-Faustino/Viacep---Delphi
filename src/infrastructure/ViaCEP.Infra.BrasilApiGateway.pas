unit ViaCEP.Infra.BrasilApiGateway;

interface

uses
  ViaCEP.Domain.Entities,
  ViaCEP.Domain.Interfaces;

type
  TBrasilApiGateway = class(TInterfacedObject, ICepGateway)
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

function TBrasilApiGateway.BuscarEndereco(const ACep: string; out AEndereco: TEndereco): Boolean;
var
  LClient: THTTPClient;
  LResponse: IHTTPResponse;
  LJson: TJSONObject;
  LContent: string;
  LUrl: string;
begin
  AEndereco := Default(TEndereco);
  Result := False;
  FLastLog := '';

  LClient := THTTPClient.Create;
  try
    LUrl := Format('https://brasilapi.com.br/api/cep/v1/%s', [ACep]);
    FLastLog := 'BrasilAPI request: ' + LUrl;
    LResponse := LClient.Get(LUrl);
    LContent := LResponse.ContentAsString(TEncoding.UTF8);
    FLastLog := FLastLog + sLineBreak +
      Format('BrasilAPI status: %d %s', [LResponse.StatusCode, LResponse.StatusText]) +
      sLineBreak + 'BrasilAPI response:' + sLineBreak + LContent;

    if LResponse.StatusCode <> 200 then
      Exit(False);

    LJson := TJSONObject.ParseJSONValue(LContent) as TJSONObject;
    try
      if not Assigned(LJson) then
        Exit(False);

      AEndereco := TCepJsonMapper.FromJson(LJson);
      AEndereco.CEP := ACep;
      Result := not AEndereco.IsEmpty;
    finally
      LJson.Free;
    end;
  finally
    LClient.Free;
  end;
end;

function TBrasilApiGateway.GetLastLog: string;
begin
  Result := FLastLog;
end;

end.
