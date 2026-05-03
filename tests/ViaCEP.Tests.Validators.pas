unit ViaCEP.Tests.Validators;

interface

uses
  DUnitX.TestFramework,
  ViaCEP.Domain.Validators;

type
  [TestFixture]
  TTestsValidators = class
  private
    FValidator: TCepValidator;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [TestCase('ValidoSemMascara', '01310100,True')]
    [TestCase('ValidoComMascara', '01310-100,True')]
    [TestCase('Vazio', ',False')]
    [TestCase('Curto', '123,False')]
    [TestCase('Longo', '123456789,False')]
    [TestCase('Letras', 'abcdefgh,False')]
    [TestCase('Misturado', '01310abc,False')]
    [TestCase('Espacos', ' 01310-100 ,True')]
    procedure DeveValidarCEP(const ACep: string; const AEsperado: Boolean);
  end;

implementation

procedure TTestsValidators.Setup;
begin
  FValidator := TCepValidator.Create;
end;

procedure TTestsValidators.TearDown;
begin
  FValidator.Free;
end;

procedure TTestsValidators.DeveValidarCEP(const ACep: string; const AEsperado: Boolean);
begin
  Assert.AreEqual(AEsperado, FValidator.Validate(ACep));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestsValidators);

end.
