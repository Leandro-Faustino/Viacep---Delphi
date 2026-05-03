unit ViaCEP.Domain.Entities;

interface

uses
  System.SysUtils,
  ViaCEP.Domain.Attributes;

type
  TEndereco = record
    [JsonKey('cep')]
    CEP: string;

    [JsonKey('logradouro')]
    [JsonKeyAlt('street')]
    Logradouro: string;

    [JsonKey('complemento')]
    Complemento: string;

    [JsonKey('bairro')]
    [JsonKeyAlt('neighborhood')]
    Bairro: string;

    [JsonKey('localidade')]
    [JsonKeyAlt('city')]
    Localidade: string;

    [JsonKey('uf')]
    [JsonKeyAlt('state')]
    UF: string;

    [JsonKey('ibge')]
    IBGE: string;

    [JsonKey('ddd')]
    DDD: string;

    [JsonIgnore]
    UltimaConsulta: TDateTime;

    function IsEmpty: Boolean;
    function ToDisplay: string;
  end;

  TCepConsulta = record
    ID: Integer;
    CEP: string;
    Endereco: TEndereco;
    DataConsulta: TDateTime;
  end;

implementation

function TEndereco.IsEmpty: Boolean;
begin
  Result :=
    CEP.Trim.IsEmpty and
    Logradouro.Trim.IsEmpty and
    Bairro.Trim.IsEmpty and
    Localidade.Trim.IsEmpty and
    UF.Trim.IsEmpty;
end;

function TEndereco.ToDisplay: string;
begin
  Result := Format('%s, %s, %s - %s, CEP %s',
    [Logradouro, Bairro, Localidade, UF, CEP]);
end;

end.
