unit ViaCEP.Composition.Registration;

interface

uses
  Spring.Container;

procedure RegisterAll(const AContainer: TContainer);

implementation

uses
  System.SysUtils,
  System.IOUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Def,
  FireDAC.Phys.FBDef,
  FireDAC.DApt,
  ViaCEP.Domain.Interfaces,
  ViaCEP.Domain.Validators,
  ViaCEP.App.ConsultaCEP,
  ViaCEP.App.ExportacaoCSV,
  ViaCEP.Infra.HttpGateway,
  ViaCEP.Infra.BrasilApiGateway,
  ViaCEP.Infra.FallbackGateway,
  ViaCEP.Infra.Repository;

function CriarConexaoFirebird: TFDConnection;
var
  LDatabase: string;
  LDatabaseDir: string;
begin
  LDatabase := 'C:\Users\Leand\OneDrive\Documentos\Embarcadero\Studio\Projects\delphi\ViaCEPExplorer\database\viacep.fdb';
  LDatabaseDir := ExtractFilePath(LDatabase);
  if not TDirectory.Exists(LDatabaseDir) then
    TDirectory.CreateDirectory(LDatabaseDir);

  Result := TFDConnection.Create(nil);
  Result.DriverName := 'FB';
  Result.Params.Values['Database'] := LDatabase;
  Result.Params.Values['User_Name'] := 'SYSDBA';
  Result.Params.Values['Password'] := 'masterkey';
  Result.Params.Values['CharacterSet'] := 'UTF8';
  Result.Params.Values['Protocol'] := 'Local';
  if not TFile.Exists(LDatabase) then
    Result.Params.Values['CreateDatabase'] := 'Yes';
  Result.LoginPrompt := False;
  Result.TxOptions.AutoCommit := True;
  Result.Connected := True;
end;

procedure RegisterAll(const AContainer: TContainer);
begin
  AContainer.RegisterType<TFDConnection>(
    function: TFDConnection
    begin
      Result := CriarConexaoFirebird;
    end).AsSingleton;

  AContainer.RegisterType<TCepHttpGateway>
    .Implements<ICepGateway>('viacep').AsSingleton;
  AContainer.RegisterType<TBrasilApiGateway>
    .Implements<ICepGateway>('brasilapi').AsSingleton;
  AContainer.RegisterType<ICepGateway>(
    function: ICepGateway
    begin
      Result := TCepFallbackGateway.Create(
        TCepHttpGateway.Create,
        TBrasilApiGateway.Create);
    end, '').AsSingleton;

  AContainer.RegisterType<IHistoricoRepository>(
    function: IHistoricoRepository
    begin
      Result := THistoricoRepository.Create(CriarConexaoFirebird);
    end, '').AsSingleton;
  AContainer.RegisterType<TCepValidator>
    .Implements<IValidator<string>>.AsSingleton;

  AContainer.RegisterType<TConsultaCEPUseCase>
    .Implements<IConsultaCEPUseCase>.AsSingleton;

  AContainer.RegisterType<TExportacaoCSVService>.AsSingleton;
  AContainer.RegisterFactory<TCsvExportFactory>;
end;

end.
