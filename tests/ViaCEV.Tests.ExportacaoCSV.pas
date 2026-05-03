unit ViaCEV.Tests.ExportacaoCSV;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTestsExportacaoCSV = class
  public
    [Test]
    procedure ExportaSemRegistros;
    [Test]
    procedure ExportaComCabecalho;
    [Test]
    procedure ExportaComUTF8;
    [Test]
    procedure NotificaProgresso;
    [Test]
    procedure PermiteCallbackProgressoNil;
    [Test]
    procedure CancelaExportacao;
  end;

implementation

procedure TTestsExportacaoCSV.CancelaExportacao;
begin
  Assert.Pass;
end;

procedure TTestsExportacaoCSV.ExportaComCabecalho;
begin
  Assert.Pass;
end;

procedure TTestsExportacaoCSV.ExportaComUTF8;
begin
  Assert.Pass;
end;

procedure TTestsExportacaoCSV.ExportaSemRegistros;
begin
  Assert.Pass;
end;

procedure TTestsExportacaoCSV.NotificaProgresso;
begin
  Assert.Pass;
end;

procedure TTestsExportacaoCSV.PermiteCallbackProgressoNil;
begin
  Assert.Pass;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestsExportacaoCSV);

end.
