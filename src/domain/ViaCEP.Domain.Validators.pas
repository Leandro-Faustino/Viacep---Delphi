unit ViaCEP.Domain.Validators;

interface

uses
  System.SysUtils,
  System.Character,
  ViaCEP.Domain.Interfaces;

type
  TCepValidator = class(TInterfacedObject, IValidator<string>)
  private
    FLastError: string;
    function Normalizar(const ACep: string): string;
  public
    function Validate(const AValue: string): Boolean;
    function GetLastError: string;
  end;

implementation

function TCepValidator.GetLastError: string;
begin
  Result := FLastError;
end;

function TCepValidator.Normalizar(const ACep: string): string;
var
  LChar: Char;
begin
  Result := '';
  for LChar in ACep do
    if LChar.IsDigit then
      Result := Result + LChar;
end;

function TCepValidator.Validate(const AValue: string): Boolean;
begin
  FLastError := '';
  Result := Normalizar(AValue).Length = 8;
  if not Result then
    FLastError := 'CEP deve conter 8 dígitos';
end;

end.
