unit ViaCEP.Infra.JsonMapper;

interface

uses
  System.JSON,
  ViaCEP.Domain.Entities;

type
  TCepJsonMapper = class
  public
    class function FromJson(const AJson: TJSONObject): TEndereco; static;
  end;

implementation

uses
  System.Rtti,
  System.SysUtils,
  ViaCEP.Domain.Attributes;

class function TCepJsonMapper.FromJson(const AJson: TJSONObject): TEndereco;
var
  LContext: TRttiContext;
  LType: TRttiType;
  LField: TRttiField;
  LAttr: TCustomAttribute;
  LJsonKey: string;
  LJsonKeyAlt: string;
  LIgnorar: Boolean;
  LPair: TJSONPair;
begin
  Result := Default(TEndereco);
  if not Assigned(AJson) then
    Exit;

  LContext := TRttiContext.Create;
  LType := LContext.GetType(TypeInfo(TEndereco));

  for LField in LType.GetFields do
  begin
    LIgnorar := False;
    LJsonKey := LField.Name.ToLower;
    LJsonKeyAlt := '';

    for LAttr in LField.GetAttributes do
    begin
      if LAttr is JsonIgnoreAttribute then
      begin
        LIgnorar := True;
        Break;
      end;

      if LAttr is JsonKeyAttribute then
        LJsonKey := JsonKeyAttribute(LAttr).Key;

      if LAttr is JsonKeyAltAttribute then
        LJsonKeyAlt := JsonKeyAltAttribute(LAttr).Key;
    end;

    if LIgnorar then
      Continue;

    LPair := AJson.Get(LJsonKey);
    if (not Assigned(LPair)) and (not LJsonKeyAlt.IsEmpty) then
      LPair := AJson.Get(LJsonKeyAlt);

    if Assigned(LPair) and (LPair.JsonValue is TJSONString) then
      LField.SetValue(@Result, TValue.From<string>(LPair.JsonValue.Value));
  end;
end;

end.
