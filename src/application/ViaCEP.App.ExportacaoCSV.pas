unit ViaCEP.App.ExportacaoCSV;

interface

uses
  System.SysUtils,
  System.Threading,
  ViaCEP.Domain.Interfaces;

type
  TExportacaoResultado = record
    Sucesso: Boolean;
    CaminhoArquivo: string;
    TotalRegistros: Integer;
    MensagemErro: string;
  end;

  TProgressoExportacao = record
    Processados: Integer;
    Total: Integer;
    Percentual: Integer;
  end;

  TExportacaoCSVService = class
  private const
    LOTE_PROGRESSO = 100;
  private
    FRepository: IHistoricoRepository;
    FTaskAtual: ITask;
    FCaminhoDestino: string;
    function CsvEscape(const AValue: string): string;
    function GerarCSV(const AOnProgresso: TProc<TProgressoExportacao>;
      out ATotal: Integer): string;
  public
    constructor Create(const ARepository: IHistoricoRepository); overload;
    constructor Create(const ARepository: IHistoricoRepository; const ACaminhoDestino: string); overload;
    procedure ExportarAsync(
      const ACaminhoDestino: string;
      const AOnProgresso: TProc<TProgressoExportacao>;
      const AOnConcluido: TProc<TExportacaoResultado>);
    procedure Cancelar;
  end;

implementation

uses
  System.Classes,
  System.IOUtils,
  System.StrUtils,
  ViaCEP.Domain.Entities;

constructor TExportacaoCSVService.Create(const ARepository: IHistoricoRepository);
begin
  inherited Create;
  if not Assigned(ARepository) then
    raise EArgumentNilException.Create('ARepository');
  FRepository := ARepository;
  FCaminhoDestino := '';
end;

constructor TExportacaoCSVService.Create(const ARepository: IHistoricoRepository;
  const ACaminhoDestino: string);
begin
  inherited Create;
  if not Assigned(ARepository) then
    raise EArgumentNilException.Create('ARepository');
  FRepository := ARepository;
  FCaminhoDestino := ACaminhoDestino;
end;

procedure TExportacaoCSVService.Cancelar;
begin
  if Assigned(FTaskAtual) and (FTaskAtual.Status = TTaskStatus.Running) then
    FTaskAtual.Cancel;
  FTaskAtual := nil;
end;

function TExportacaoCSVService.CsvEscape(const AValue: string): string;
begin
  Result := AValue.Replace('"', '""');
  if AValue.Contains(';') or AValue.Contains('"') or AValue.Contains(#13) or AValue.Contains(#10) then
    Result := '"' + Result + '"';
end;

procedure TExportacaoCSVService.ExportarAsync(
  const ACaminhoDestino: string;
  const AOnProgresso: TProc<TProgressoExportacao>;
  const AOnConcluido: TProc<TExportacaoResultado>);
var
  LCaminho: string;
begin
  Cancelar;
  LCaminho := ACaminhoDestino;
  if LCaminho.IsEmpty then
    LCaminho := FCaminhoDestino;
  if LCaminho.IsEmpty then
    LCaminho := TPath.Combine(TPath.GetDocumentsPath, 'historico_viacep.csv');

  FTaskAtual := TTask.Run(
    procedure
    var
      LConteudo: string;
      LResultado: TExportacaoResultado;
      LResultadoCaptura: TExportacaoResultado;
      LTotal: Integer;
      LMensagemErro: string;
    begin
      try
        LConteudo := GerarCSV(AOnProgresso, LTotal);
        if TTask.CurrentTask.Status = TTaskStatus.Canceled then
          Exit;

        TFile.WriteAllText(LCaminho, LConteudo, TEncoding.UTF8);

        LResultado.Sucesso := True;
        LResultado.CaminhoArquivo := LCaminho;
        LResultado.TotalRegistros := LTotal;
        LResultado.MensagemErro := '';
        LResultadoCaptura := LResultado;
        TThread.Queue(nil,
          procedure
          begin
            if Assigned(AOnConcluido) then
              AOnConcluido(LResultadoCaptura);
          end);
      except
        on E: Exception do
        begin
          if TTask.CurrentTask.Status = TTaskStatus.Canceled then
            Exit;

          LMensagemErro := E.Message;
          LResultado.Sucesso := False;
          LResultado.CaminhoArquivo := LCaminho;
          LResultado.TotalRegistros := 0;
          LResultado.MensagemErro := LMensagemErro;
          LResultadoCaptura := LResultado;
          TThread.Queue(nil,
            procedure
            begin
              if Assigned(AOnConcluido) then
                AOnConcluido(LResultadoCaptura);
            end);
        end;
      end;
    end);
end;

function TExportacaoCSVService.GerarCSV(const AOnProgresso: TProc<TProgressoExportacao>;
  out ATotal: Integer): string;
var
  LConsultas: TArray<TCepConsulta>;
  LBuilder: TStringBuilder;
  I: Integer;
  LProgresso: TProgressoExportacao;
  LCaptura: TProgressoExportacao;
begin
  LConsultas := FRepository.Listar;
  ATotal := Length(LConsultas);
  LBuilder := TStringBuilder.Create;
  try
    LBuilder.AppendLine('CEP;Logradouro;Complemento;Bairro;Localidade;UF;IBGE;DDD;DataConsulta');
    for I := 0 to ATotal - 1 do
    begin
      if TTask.CurrentTask.Status = TTaskStatus.Canceled then
        Exit('');

      LBuilder
        .Append(CsvEscape(LConsultas[I].CEP)).Append(';')
        .Append(CsvEscape(LConsultas[I].Endereco.Logradouro)).Append(';')
        .Append(CsvEscape(LConsultas[I].Endereco.Complemento)).Append(';')
        .Append(CsvEscape(LConsultas[I].Endereco.Bairro)).Append(';')
        .Append(CsvEscape(LConsultas[I].Endereco.Localidade)).Append(';')
        .Append(CsvEscape(LConsultas[I].Endereco.UF)).Append(';')
        .Append(CsvEscape(LConsultas[I].Endereco.IBGE)).Append(';')
        .Append(CsvEscape(LConsultas[I].Endereco.DDD)).Append(';')
        .Append(DateTimeToStr(LConsultas[I].DataConsulta))
        .AppendLine;

      if Assigned(AOnProgresso) and (((I + 1) mod LOTE_PROGRESSO = 0) or (I + 1 = ATotal)) then
      begin
        LProgresso.Processados := I + 1;
        LProgresso.Total := ATotal;
        if ATotal = 0 then
          LProgresso.Percentual := 100
        else
          LProgresso.Percentual := Round((LProgresso.Processados / ATotal) * 100);
        LCaptura := LProgresso;
        TThread.Queue(nil,
          procedure
          begin
            AOnProgresso(LCaptura);
          end);
      end;
    end;
    Result := LBuilder.ToString;
  finally
    LBuilder.Free;
  end;
end;

end.
