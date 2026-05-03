unit ViaCEP.Infra.FallbackGateway;

interface

uses
  System.SysUtils,
  Spring.Container.Common,
  ViaCEP.Domain.Entities,
  ViaCEP.Domain.Interfaces;

type
  TCepFallbackGateway = class(TInterfacedObject, ICepGateway)
  private
    FPrimario: ICepGateway;
    FSecundario: ICepGateway;
    FLastLog: string;
  public
    constructor Create(
      [Inject('viacep')] const APrimario: ICepGateway;
      [Inject('brasilapi')] const ASecundario: ICepGateway);
    function BuscarEndereco(const ACep: string; out AEndereco: TEndereco): Boolean;
    function GetLastLog: string;
  end;

implementation

constructor TCepFallbackGateway.Create(
  const APrimario: ICepGateway;
  const ASecundario: ICepGateway);
begin
  inherited Create;
  if not Assigned(APrimario) then
    raise EArgumentNilException.Create('APrimario');
  if not Assigned(ASecundario) then
    raise EArgumentNilException.Create('ASecundario');
  FPrimario := APrimario;
  FSecundario := ASecundario;
end;

function TCepFallbackGateway.BuscarEndereco(const ACep: string; out AEndereco: TEndereco): Boolean;
begin
  FLastLog := '';
  try
    Result := FPrimario.BuscarEndereco(ACep, AEndereco);
    FLastLog := FPrimario.GetLastLog;
    if Result then
      Exit;
  except
    on E: Exception do
      FLastLog := FPrimario.GetLastLog + sLineBreak + 'ViaCEP exception: ' + E.Message;
  end;

  Result := FSecundario.BuscarEndereco(ACep, AEndereco);
  if not FLastLog.IsEmpty then
    FLastLog := FLastLog + sLineBreak + sLineBreak;
  FLastLog := FLastLog + FSecundario.GetLastLog;
end;

function TCepFallbackGateway.GetLastLog: string;
begin
  Result := FLastLog;
end;

end.
