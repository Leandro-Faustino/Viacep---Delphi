unit ViaCEP.Tests.Repository;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTestsRepository = class
  public
    [Test]
    procedure ContratoSalvar;
    [Test]
    procedure ContratoSalvarLote;
    [Test]
    procedure ContratoListar;
    [Test]
    procedure ContratoPesquisarPorCidade;
  end;

implementation

uses
  Delphi.Mocks,
  ViaCEP.Domain.Entities,
  ViaCEP.Domain.Interfaces;

procedure TTestsRepository.ContratoListar;
var
  LMock: TMock<IHistoricoRepository>;
begin
  LMock := TMock<IHistoricoRepository>.Create;
  LMock.Setup.WillReturn(TArray<TCepConsulta>.Create).When.Listar;
  Assert.AreEqual(0, Length(LMock.Instance.Listar));
end;

procedure TTestsRepository.ContratoPesquisarPorCidade;
var
  LMock: TMock<IHistoricoRepository>;
begin
  LMock := TMock<IHistoricoRepository>.Create;
  LMock.Setup.WillReturn(TArray<TCepConsulta>.Create).When.PesquisarPorCidade('São Paulo');
  Assert.AreEqual(0, Length(LMock.Instance.PesquisarPorCidade('São Paulo')));
end;

procedure TTestsRepository.ContratoSalvar;
var
  LMock: TMock<IHistoricoRepository>;
  LConsulta: TCepConsulta;
begin
  LMock := TMock<IHistoricoRepository>.Create;
  LConsulta := Default(TCepConsulta);
  LMock.Setup.Expect.Once.When.Salvar(LConsulta);
  LMock.Instance.Salvar(LConsulta);
  LMock.Verify('Salvar deve ser chamado uma vez');
end;

procedure TTestsRepository.ContratoSalvarLote;
var
  LMock: TMock<IHistoricoRepository>;
  LConsultas: TArray<TCepConsulta>;
begin
  LMock := TMock<IHistoricoRepository>.Create;
  SetLength(LConsultas, 1);
  LMock.Setup.Expect.Once.When.SalvarLote(LConsultas);
  LMock.Instance.SalvarLote(LConsultas);
  LMock.Verify('SalvarLote deve ser chamado uma vez');
end;

initialization
  TDUnitX.RegisterTestFixture(TTestsRepository);

end.
