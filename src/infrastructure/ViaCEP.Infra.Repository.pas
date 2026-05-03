unit ViaCEP.Infra.Repository;

interface

uses
  FireDAC.Comp.Client,
  ViaCEP.Domain.Entities,
  ViaCEP.Domain.Interfaces;

type
  THistoricoRepository = class(TInterfacedObject, IHistoricoRepository)
  private
    FConnection: TFDConnection;
    procedure EnsureSchema;
    function QueryToArray(const ASQL: string; const AParamName: string = '';
      const AParamValue: string = ''): TArray<TCepConsulta>;
  public
    constructor Create(const AConnection: TFDConnection);
    procedure Salvar(const AConsulta: TCepConsulta);
    procedure SalvarLote(const AConsultas: TArray<TCepConsulta>);
    function Listar: TArray<TCepConsulta>;
    function PesquisarPorCidade(const ACidade: string): TArray<TCepConsulta>;
  end;

implementation

uses
  System.SysUtils,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Stan.Param;

constructor THistoricoRepository.Create(const AConnection: TFDConnection);
begin
  inherited Create;
  if not Assigned(AConnection) then
    raise EArgumentNilException.Create('AConnection');
  FConnection := AConnection;
  EnsureSchema;
end;

procedure THistoricoRepository.EnsureSchema;
var
  LQry: TFDQuery;
  LTabelaExiste: Boolean;
begin
  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := FConnection;
    LQry.SQL.Text :=
      'SELECT 1 FROM RDB$RELATIONS ' +
      'WHERE RDB$RELATION_NAME = :NOME AND RDB$SYSTEM_FLAG = 0';
    LQry.ParamByName('NOME').AsString := 'HISTORICO';
    LQry.Open;
    LTabelaExiste := not LQry.IsEmpty;
  finally
    LQry.Free;
  end;

  if LTabelaExiste then
    Exit;

  FConnection.ExecSQL(
    'CREATE TABLE HISTORICO (' +
    'ID INTEGER NOT NULL, ' +
    'CEP VARCHAR(9) CHARACTER SET UTF8 NOT NULL, ' +
    'LOGRADOURO VARCHAR(120) CHARACTER SET UTF8, ' +
    'COMPLEMENTO VARCHAR(120) CHARACTER SET UTF8, ' +
    'BAIRRO VARCHAR(120) CHARACTER SET UTF8, ' +
    'LOCALIDADE VARCHAR(120) CHARACTER SET UTF8, ' +
    'UF VARCHAR(2) CHARACTER SET UTF8, ' +
    'IBGE VARCHAR(20) CHARACTER SET UTF8, ' +
    'DDD VARCHAR(4) CHARACTER SET UTF8, ' +
    'DATA_CONSULTA TIMESTAMP NOT NULL, ' +
    'CONSTRAINT PK_HISTORICO PRIMARY KEY (ID))');

  FConnection.ExecSQL('CREATE GENERATOR GEN_HISTORICO_ID');
  FConnection.ExecSQL(
    'CREATE TRIGGER BI_HISTORICO FOR HISTORICO ' +
    'ACTIVE BEFORE INSERT POSITION 0 ' +
    'AS ' +
    'BEGIN ' +
    '  IF (NEW.ID IS NULL) THEN ' +
    '    NEW.ID = GEN_ID(GEN_HISTORICO_ID, 1); ' +
    'END');
end;

function THistoricoRepository.Listar: TArray<TCepConsulta>;
begin
  Result := QueryToArray(
    'SELECT ID, CEP, LOGRADOURO, COMPLEMENTO, BAIRRO, LOCALIDADE, UF, IBGE, DDD, DATA_CONSULTA ' +
    'FROM HISTORICO ORDER BY DATA_CONSULTA DESC');
end;

function THistoricoRepository.PesquisarPorCidade(const ACidade: string): TArray<TCepConsulta>;
var
  LCidade: string;
begin
  LCidade := Trim(ACidade);
  if LCidade.IsEmpty then
    Exit(Listar);

  Result := QueryToArray(
    'SELECT ID, CEP, LOGRADOURO, COMPLEMENTO, BAIRRO, LOCALIDADE, UF, IBGE, DDD, DATA_CONSULTA ' +
    'FROM HISTORICO WHERE LOCALIDADE CONTAINING :CIDADE ' +
    'ORDER BY DATA_CONSULTA DESC',
    'CIDADE',
    LCidade);
end;

function THistoricoRepository.QueryToArray(const ASQL: string; const AParamName: string;
  const AParamValue: string): TArray<TCepConsulta>;
var
  LQry: TFDQuery;
  LLista: TList<TCepConsulta>;
  LConsulta: TCepConsulta;
begin
  LLista := TList<TCepConsulta>.Create;
  try
    LQry := TFDQuery.Create(nil);
    try
      LQry.Connection := FConnection;
      LQry.SQL.Text := ASQL;
      if not AParamName.IsEmpty then
      begin
        LQry.ParamByName(AParamName).DataType := ftString;
        LQry.ParamByName(AParamName).AsString := AParamValue;
      end;
      LQry.Open;

      while not LQry.Eof do
      begin
        LConsulta := Default(TCepConsulta);
        LConsulta.ID := LQry.FieldByName('ID').AsInteger;
        LConsulta.CEP := LQry.FieldByName('CEP').AsString;
        LConsulta.Endereco.CEP := LQry.FieldByName('CEP').AsString;
        LConsulta.Endereco.Logradouro := LQry.FieldByName('LOGRADOURO').AsString;
        LConsulta.Endereco.Complemento := LQry.FieldByName('COMPLEMENTO').AsString;
        LConsulta.Endereco.Bairro := LQry.FieldByName('BAIRRO').AsString;
        LConsulta.Endereco.Localidade := LQry.FieldByName('LOCALIDADE').AsString;
        LConsulta.Endereco.UF := LQry.FieldByName('UF').AsString;
        LConsulta.Endereco.IBGE := LQry.FieldByName('IBGE').AsString;
        LConsulta.Endereco.DDD := LQry.FieldByName('DDD').AsString;
        LConsulta.DataConsulta := LQry.FieldByName('DATA_CONSULTA').AsDateTime;
        LLista.Add(LConsulta);
        LQry.Next;
      end;

      Result := LLista.ToArray;
    finally
      LQry.Free;
    end;
  finally
    LLista.Free;
  end;
end;

procedure THistoricoRepository.Salvar(const AConsulta: TCepConsulta);
var
  LQry: TFDQuery;
begin
  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := FConnection;
    LQry.SQL.Text :=
      'INSERT INTO HISTORICO (CEP, LOGRADOURO, COMPLEMENTO, BAIRRO, LOCALIDADE, UF, IBGE, DDD, DATA_CONSULTA) ' +
      'VALUES (:CEP, :LOGRADOURO, :COMPLEMENTO, :BAIRRO, :LOCALIDADE, :UF, :IBGE, :DDD, :DATA_CONSULTA)';

    LQry.ParamByName('CEP').DataType := ftString;
    LQry.ParamByName('LOGRADOURO').DataType := ftString;
    LQry.ParamByName('COMPLEMENTO').DataType := ftString;
    LQry.ParamByName('BAIRRO').DataType := ftString;
    LQry.ParamByName('LOCALIDADE').DataType := ftString;
    LQry.ParamByName('UF').DataType := ftString;
    LQry.ParamByName('IBGE').DataType := ftString;
    LQry.ParamByName('DDD').DataType := ftString;
    LQry.ParamByName('DATA_CONSULTA').DataType := ftDateTime;

    LQry.ParamByName('CEP').AsString := AConsulta.CEP;
    LQry.ParamByName('LOGRADOURO').AsString := AConsulta.Endereco.Logradouro;
    LQry.ParamByName('COMPLEMENTO').AsString := AConsulta.Endereco.Complemento;
    LQry.ParamByName('BAIRRO').AsString := AConsulta.Endereco.Bairro;
    LQry.ParamByName('LOCALIDADE').AsString := AConsulta.Endereco.Localidade;
    LQry.ParamByName('UF').AsString := AConsulta.Endereco.UF;
    LQry.ParamByName('IBGE').AsString := AConsulta.Endereco.IBGE;
    LQry.ParamByName('DDD').AsString := AConsulta.Endereco.DDD;
    LQry.ParamByName('DATA_CONSULTA').AsDateTime := AConsulta.DataConsulta;

    LQry.ExecSQL;
    if FConnection.InTransaction then
      FConnection.Commit;
  finally
    LQry.Free;
  end;
end;

procedure THistoricoRepository.SalvarLote(const AConsultas: TArray<TCepConsulta>);
var
  LQry: TFDQuery;
  I: Integer;
  LCount: Integer;
begin
  LCount := Length(AConsultas);
  if LCount = 0 then
    Exit;

  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := FConnection;
    LQry.SQL.Text :=
      'INSERT INTO HISTORICO (CEP, LOGRADOURO, COMPLEMENTO, BAIRRO, LOCALIDADE, UF, IBGE, DDD, DATA_CONSULTA) ' +
      'VALUES (:CEP, :LOGRADOURO, :COMPLEMENTO, :BAIRRO, :LOCALIDADE, :UF, :IBGE, :DDD, :DATA_CONSULTA)';
    LQry.Params.ArraySize := LCount;

    for I := 0 to LCount - 1 do
    begin
      LQry.Params.ParamByName('CEP').AsStrings[I] := AConsultas[I].CEP;
      LQry.Params.ParamByName('LOGRADOURO').AsStrings[I] := AConsultas[I].Endereco.Logradouro;
      LQry.Params.ParamByName('COMPLEMENTO').AsStrings[I] := AConsultas[I].Endereco.Complemento;
      LQry.Params.ParamByName('BAIRRO').AsStrings[I] := AConsultas[I].Endereco.Bairro;
      LQry.Params.ParamByName('LOCALIDADE').AsStrings[I] := AConsultas[I].Endereco.Localidade;
      LQry.Params.ParamByName('UF').AsStrings[I] := AConsultas[I].Endereco.UF;
      LQry.Params.ParamByName('IBGE').AsStrings[I] := AConsultas[I].Endereco.IBGE;
      LQry.Params.ParamByName('DDD').AsStrings[I] := AConsultas[I].Endereco.DDD;
      LQry.Params.ParamByName('DATA_CONSULTA').AsDateTimes[I] := AConsultas[I].DataConsulta;
    end;

    LQry.Execute(LCount);
  finally
    LQry.Free;
  end;
end;

end.
