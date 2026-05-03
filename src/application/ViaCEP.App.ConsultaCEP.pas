unit ViaCEP.App.ConsultaCEP;

interface

uses
  System.SysUtils,
  System.Threading,
  ViaCEP.Domain.Entities,
  ViaCEP.Domain.Interfaces;

type
  TConsultaCEPUseCase = class(TInterfacedObject, IConsultaCEPUseCase)
  private
    FGateway: ICepGateway;
    FValidator: IValidator<string>;
    FRepository: IHistoricoRepository;
    FTaskAtual: ITask;
    FSequencia: Integer;
    function NormalizarCep(const ACep: string): string;
    procedure CancelarTaskAnterior;
  public
    constructor Create(
      const AGateway: ICepGateway;
      const AValidator: IValidator<string>;
      const ARepository: IHistoricoRepository);
    procedure Executar(
      const ACep: string;
      const AOnSucesso: TProc<TEndereco>;
      const AOnErro: TProc<string>;
      const AOnLog: TProc<string>);
    procedure Cancelar;
  end;

implementation

uses
  System.Character,
  System.Classes;

constructor TConsultaCEPUseCase.Create(
  const AGateway: ICepGateway;
  const AValidator: IValidator<string>;
  const ARepository: IHistoricoRepository);
begin
  inherited Create;
  if not Assigned(AGateway) then
    raise EArgumentNilException.Create('AGateway');
  if not Assigned(AValidator) then
    raise EArgumentNilException.Create('AValidator');
  if not Assigned(ARepository) then
    raise EArgumentNilException.Create('ARepository');
  FGateway := AGateway;
  FValidator := AValidator;
  FRepository := ARepository;
end;

procedure TConsultaCEPUseCase.Cancelar;
var
  LTask: ITask;
begin
  Inc(FSequencia);
  LTask := FTaskAtual;
  if Assigned(LTask) then
  begin
    if LTask.Status = TTaskStatus.Running then
      LTask.Cancel;
    LTask.Wait;
  end;
  FTaskAtual := nil;
end;

procedure TConsultaCEPUseCase.CancelarTaskAnterior;
begin
  if Assigned(FTaskAtual) and (FTaskAtual.Status = TTaskStatus.Running) then
    FTaskAtual.Cancel;
  FTaskAtual := nil;
end;

procedure TConsultaCEPUseCase.Executar(
  const ACep: string;
  const AOnSucesso: TProc<TEndereco>;
  const AOnErro: TProc<string>;
  const AOnLog: TProc<string>);
var
  LCep: string;
  LSequencia: Integer;
begin
  CancelarTaskAnterior;
  Inc(FSequencia);
  LSequencia := FSequencia;
  LCep := NormalizarCep(ACep);

  if Assigned(AOnLog) then
    AOnLog(FormatDateTime('hh:nn:ss.zzz', Now) + ' Iniciando consulta. CEP normalizado: ' + LCep);

  if not FValidator.Validate(LCep) then
  begin
    if Assigned(AOnLog) then
      AOnLog(FormatDateTime('hh:nn:ss.zzz', Now) + ' CEP inválido: ' + FValidator.GetLastError);
    if Assigned(AOnErro) then
      AOnErro(FValidator.GetLastError);
    Exit;
  end;

  FTaskAtual := TTask.Run(
    procedure
    var
      LEndereco: TEndereco;
      LEnderecoCaptura: TEndereco;
      LConsulta: TCepConsulta;
      LConsultaCaptura: TCepConsulta;
      LMensagemErro: string;
      LLogGateway: string;
    begin
      try
        if LSequencia <> FSequencia then
          Exit;

        if not FGateway.BuscarEndereco(LCep, LEndereco) then
        begin
          LLogGateway := FGateway.GetLastLog;
          if LSequencia <> FSequencia then
            Exit;

          TThread.Queue(nil,
            procedure
            begin
              if LSequencia <> FSequencia then
                Exit;
              if Assigned(AOnLog) then
                AOnLog(LLogGateway);
              if Assigned(AOnErro) then
                AOnErro('CEP nao encontrado');
            end);
          Exit;
        end;

        LLogGateway := FGateway.GetLastLog;
        if LSequencia <> FSequencia then
          Exit;

        LEndereco.UltimaConsulta := Now;
        LConsulta := Default(TCepConsulta);
        LConsulta.CEP := LCep;
        LConsulta.Endereco := LEndereco;
        LConsulta.DataConsulta := LEndereco.UltimaConsulta;

        LEnderecoCaptura := LEndereco;
        LConsultaCaptura := LConsulta;
        TThread.Queue(nil,
          procedure
          begin
            if LSequencia <> FSequencia then
              Exit;

            try
              if Assigned(AOnLog) then
                AOnLog(LLogGateway);
              if Assigned(AOnLog) then
                AOnLog(FormatDateTime('hh:nn:ss.zzz', Now) + ' Salvando historico no Firebird...');
              FRepository.Salvar(LConsultaCaptura);
              if Assigned(AOnLog) then
                AOnLog(FormatDateTime('hh:nn:ss.zzz', Now) + ' Historico salvo com sucesso.');
              if Assigned(AOnSucesso) then
                AOnSucesso(LEnderecoCaptura);
            except
              on E: Exception do
              begin
                if Assigned(AOnLog) then
                  AOnLog(FormatDateTime('hh:nn:ss.zzz', Now) + ' Erro Firebird/FireDAC: ' + E.Message);
                if Assigned(AOnErro) then
                  AOnErro('Erro ao salvar historico: ' + E.Message);
              end;
            end;
          end);
      except
        on E: Exception do
        begin
          if LSequencia <> FSequencia then
            Exit;

          LMensagemErro := 'Erro durante consulta HTTP/mapeamento: ' + E.Message;
          TThread.Queue(nil,
            procedure
            begin
              if LSequencia <> FSequencia then
                Exit;
              if Assigned(AOnLog) then
                AOnLog(LMensagemErro);
              if Assigned(AOnErro) then
                AOnErro(LMensagemErro);
            end);
        end;
      end;
    end);
end;

function TConsultaCEPUseCase.NormalizarCep(const ACep: string): string;
var
  LChar: Char;
begin
  Result := '';
  for LChar in ACep do
    if LChar.IsDigit then
      Result := Result + LChar;
end;

end.
