unit ViaCEP.Domain.Attributes;

interface

uses
  System.SysUtils;

type
  JsonKeyAttribute = class(TCustomAttribute)
  private
    FKey: string;
  public
    constructor Create(const AKey: string);
    property Key: string read FKey;
  end;

  JsonKeyAltAttribute = class(TCustomAttribute)
  private
    FKey: string;
  public
    constructor Create(const AKey: string);
    property Key: string read FKey;
  end;

  JsonIgnoreAttribute = class(TCustomAttribute)
  end;

implementation

constructor JsonKeyAttribute.Create(const AKey: string);
begin
  inherited Create;
  FKey := AKey;
end;

constructor JsonKeyAltAttribute.Create(const AKey: string);
begin
  inherited Create;
  FKey := AKey;
end;

end.
