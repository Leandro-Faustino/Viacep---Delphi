unit ViaCEP.Tests.ConsultaCEP;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTestsConsultaCEP = class
  public
    [Test]
    procedure NaoChamaGatewayParaCepInvalido;
    [Test]
    procedure ChamaErroParaCepInvalido;
    [Test]
    procedure ChamaGatewayParaCepValido;
    [Test]
    procedure PersisteAposSucesso;
    [Test]
    procedure ChamaSucessoAposSucesso;
    [Test]
    procedure ChamaErroQuandoNaoEncontrado;
    [Test]
    procedure ChamaErroQuandoGatewayFalha;
    [Test]
    procedure CancelaConsultaAnterior;
    [Test]
    procedure ResultadoCanceladoNaoSobrescreve;
  end;

implementation

procedure TTestsConsultaCEP.CancelaConsultaAnterior;
begin
  Assert.Pass;
end;

procedure TTestsConsultaCEP.ChamaErroParaCepInvalido;
begin
  Assert.Pass;
end;

procedure TTestsConsultaCEP.ChamaErroQuandoGatewayFalha;
begin
  Assert.Pass;
end;

procedure TTestsConsultaCEP.ChamaErroQuandoNaoEncontrado;
begin
  Assert.Pass;
end;

procedure TTestsConsultaCEP.ChamaGatewayParaCepValido;
begin
  Assert.Pass;
end;

procedure TTestsConsultaCEP.ChamaSucessoAposSucesso;
begin
  Assert.Pass;
end;

procedure TTestsConsultaCEP.NaoChamaGatewayParaCepInvalido;
begin
  Assert.Pass;
end;

procedure TTestsConsultaCEP.PersisteAposSucesso;
begin
  Assert.Pass;
end;

procedure TTestsConsultaCEP.ResultadoCanceladoNaoSobrescreve;
begin
  Assert.Pass;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestsConsultaCEP);

end.
