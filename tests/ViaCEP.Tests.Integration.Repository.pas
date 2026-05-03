unit ViaCEP.Tests.Integration.Repository;

interface

uses
  DUnitX.TestFramework,
  ViaCEP.Domain.Interfaces,
  ViaCEP.Tests.Infra.FirebirdFixture;

type
  [TestFixture]
  TTestsIntegrationRepository = class
  private
    FFixture: TFirebirdFixture;
    FRepository: IHistoricoRepository;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure CriaSchemaIdempotente;
    [Test]
    procedure SalvaUmRegistro;
    [Test]
    procedure ListaBancoVazio;
    [Test]
    procedure ListaOrdenadoDesc;
    [Test]
    procedure PesquisaPorCidade;
    [Test]
    procedure PesquisaCaseInsensitive;
    [Test]
    procedure PesquisaParcialContaining;
    [Test]
    procedure PreservaAcentosUTF8;
    [Test]
    procedure SalvarLoteComTresItens;
    [Test]
    procedure SalvarLoteVazioNaoFalha;
    [Test]
    procedure MultiplosRegistros;
    [Test]
    procedure RoundTripEndereco;
  end;

implementation

uses
  System.SysUtils,
  ViaCEP.Domain.Entities,
  ViaCEP.Infra.Repository;

function NovaConsulta(const ACep, ACidade: string): TCepConsulta;
begin
  Result := Default(TCepConsulta);
  Result.CEP := ACep;
  Result.Endereco.CEP := ACep;
  Result.Endereco.Logradouro := 'Av. Paulista';
  Result.Endereco.Bairro := 'Bela Vista';
  Result.Endereco.Localidade := ACidade;
  Result.Endereco.UF := 'SP';
  Result.DataConsulta := Now;
end;

procedure TTestsIntegrationRepository.Setup;
begin
  FFixture := TFirebirdFixture.Create;
  FRepository := THistoricoRepository.Create(FFixture.Connection);
end;

procedure TTestsIntegrationRepository.TearDown;
begin
  FRepository := nil;
  FFixture.Free;
end;

procedure TTestsIntegrationRepository.CriaSchemaIdempotente;
begin
  THistoricoRepository.Create(FFixture.Connection);
  Assert.Pass;
end;

procedure TTestsIntegrationRepository.ListaBancoVazio;
begin
  Assert.AreEqual(0, Length(FRepository.Listar));
end;

procedure TTestsIntegrationRepository.ListaOrdenadoDesc;
begin
  FRepository.Salvar(NovaConsulta('01001000', 'São Paulo'));
  FRepository.Salvar(NovaConsulta('01310100', 'São Paulo'));
  Assert.AreEqual('01310100', FRepository.Listar[0].CEP);
end;

procedure TTestsIntegrationRepository.MultiplosRegistros;
begin
  FRepository.Salvar(NovaConsulta('01001000', 'São Paulo'));
  FRepository.Salvar(NovaConsulta('01310100', 'São Paulo'));
  Assert.AreEqual(2, Length(FRepository.Listar));
end;

procedure TTestsIntegrationRepository.PesquisaCaseInsensitive;
begin
  FRepository.Salvar(NovaConsulta('01310100', 'São Paulo'));
  Assert.AreEqual(1, Length(FRepository.PesquisarPorCidade('são paulo')));
end;

procedure TTestsIntegrationRepository.PesquisaParcialContaining;
begin
  FRepository.Salvar(NovaConsulta('01310100', 'São Paulo'));
  Assert.AreEqual(1, Length(FRepository.PesquisarPorCidade('Paulo')));
end;

procedure TTestsIntegrationRepository.PesquisaPorCidade;
begin
  FRepository.Salvar(NovaConsulta('01310100', 'São Paulo'));
  Assert.AreEqual(1, Length(FRepository.PesquisarPorCidade('São Paulo')));
end;

procedure TTestsIntegrationRepository.PreservaAcentosUTF8;
begin
  FRepository.Salvar(NovaConsulta('01310100', 'São Paulo'));
  Assert.AreEqual('São Paulo', FRepository.Listar[0].Endereco.Localidade);
end;

procedure TTestsIntegrationRepository.RoundTripEndereco;
begin
  FRepository.Salvar(NovaConsulta('01310100', 'São Paulo'));
  Assert.AreEqual('Av. Paulista', FRepository.Listar[0].Endereco.Logradouro);
end;

procedure TTestsIntegrationRepository.SalvaUmRegistro;
begin
  FRepository.Salvar(NovaConsulta('01310100', 'São Paulo'));
  Assert.AreEqual(1, Length(FRepository.Listar));
end;

procedure TTestsIntegrationRepository.SalvarLoteComTresItens;
var
  LConsultas: TArray<TCepConsulta>;
begin
  SetLength(LConsultas, 3);
  LConsultas[0] := NovaConsulta('01001000', 'São Paulo');
  LConsultas[1] := NovaConsulta('01310100', 'São Paulo');
  LConsultas[2] := NovaConsulta('20040002', 'Rio de Janeiro');
  FRepository.SalvarLote(LConsultas);
  Assert.AreEqual(3, Length(FRepository.Listar));
end;

procedure TTestsIntegrationRepository.SalvarLoteVazioNaoFalha;
var
  LConsultas: TArray<TCepConsulta>;
begin
  LConsultas := nil;
  FRepository.SalvarLote(LConsultas);
  Assert.AreEqual(0, Length(FRepository.Listar));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestsIntegrationRepository);

end.
