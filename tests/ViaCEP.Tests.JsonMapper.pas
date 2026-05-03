unit ViaCEP.Tests.JsonMapper;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTestsJsonMapper = class
  public
    [Test]
    procedure MapeiaCepViaCEP;
    [Test]
    procedure MapeiaLogradouroViaCEP;
    [Test]
    procedure MapeiaComplementoViaCEP;
    [Test]
    procedure MapeiaBairroViaCEP;
    [Test]
    procedure MapeiaLocalidadeViaCEP;
    [Test]
    procedure MapeiaUFViaCEP;
    [Test]
    procedure MapeiaBrasilApiStreet;
    [Test]
    procedure MapeiaBrasilApiCity;
    [Test]
    procedure IgnoraUltimaConsulta;
  end;

implementation

uses
  System.JSON,
  ViaCEP.Infra.JsonMapper;

procedure TTestsJsonMapper.IgnoraUltimaConsulta;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"cep":"01310-100","UltimaConsulta":"2026-05-02"}') as TJSONObject;
  try
    Assert.AreEqual(0.0, TCepJsonMapper.FromJson(LJson).UltimaConsulta);
  finally
    LJson.Free;
  end;
end;

procedure TTestsJsonMapper.MapeiaBairroViaCEP;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"bairro":"Bela Vista"}') as TJSONObject;
  try
    Assert.AreEqual('Bela Vista', TCepJsonMapper.FromJson(LJson).Bairro);
  finally
    LJson.Free;
  end;
end;

procedure TTestsJsonMapper.MapeiaBrasilApiCity;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"city":"São Paulo"}') as TJSONObject;
  try
    Assert.AreEqual('São Paulo', TCepJsonMapper.FromJson(LJson).Localidade);
  finally
    LJson.Free;
  end;
end;

procedure TTestsJsonMapper.MapeiaBrasilApiStreet;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"street":"Av. Paulista"}') as TJSONObject;
  try
    Assert.AreEqual('Av. Paulista', TCepJsonMapper.FromJson(LJson).Logradouro);
  finally
    LJson.Free;
  end;
end;

procedure TTestsJsonMapper.MapeiaCepViaCEP;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"cep":"01310-100"}') as TJSONObject;
  try
    Assert.AreEqual('01310-100', TCepJsonMapper.FromJson(LJson).CEP);
  finally
    LJson.Free;
  end;
end;

procedure TTestsJsonMapper.MapeiaComplementoViaCEP;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"complemento":"lado ímpar"}') as TJSONObject;
  try
    Assert.AreEqual('lado ímpar', TCepJsonMapper.FromJson(LJson).Complemento);
  finally
    LJson.Free;
  end;
end;

procedure TTestsJsonMapper.MapeiaLocalidadeViaCEP;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"localidade":"São Paulo"}') as TJSONObject;
  try
    Assert.AreEqual('São Paulo', TCepJsonMapper.FromJson(LJson).Localidade);
  finally
    LJson.Free;
  end;
end;

procedure TTestsJsonMapper.MapeiaLogradouroViaCEP;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"logradouro":"Av. Paulista"}') as TJSONObject;
  try
    Assert.AreEqual('Av. Paulista', TCepJsonMapper.FromJson(LJson).Logradouro);
  finally
    LJson.Free;
  end;
end;

procedure TTestsJsonMapper.MapeiaUFViaCEP;
var
  LJson: TJSONObject;
begin
  LJson := TJSONObject.ParseJSONValue('{"uf":"SP"}') as TJSONObject;
  try
    Assert.AreEqual('SP', TCepJsonMapper.FromJson(LJson).UF);
  finally
    LJson.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestsJsonMapper);

end.
