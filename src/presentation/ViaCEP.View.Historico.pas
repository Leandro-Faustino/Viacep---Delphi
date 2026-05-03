unit ViaCEP.View.Historico;

interface

uses
  System.Classes,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.Controls,
  Vcl.ComCtrls,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  ViaCEP.App.ExportacaoCSV,
  ViaCEP.Domain.Entities,
  ViaCEP.Domain.Interfaces;

type
  TFormHistorico = class(TForm)
  private
    FRepository: IHistoricoRepository;
    FExportacao: TExportacaoCSVService;
    EdtFiltro: TEdit;
    BtnFiltrar: TButton;
    BtnExportar: TButton;
    BtnCancelarExportacao: TButton;
    BtnDemoLote: TButton;
    HeaderPanel: TPanel;
    ToolbarPanel: TPanel;
    GridPanel: TPanel;
    LblTitle: TLabel;
    LblSubtitle: TLabel;
    LblFiltro: TLabel;
    LblDados: TLabel;
    MemoDados: TMemo;
    PrgExportacao: TProgressBar;
    procedure BtnCancelarExportacaoClick(Sender: TObject);
    procedure BtnDemoLoteClick(Sender: TObject);
    procedure BtnExportarClick(Sender: TObject);
    procedure BtnFiltrarClick(Sender: TObject);
    procedure EdtFiltroKeyPress(Sender: TObject; var Key: Char);
    procedure CarregarDados(const AConsultas: TArray<TCepConsulta>);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

implementation

uses
  System.SysUtils,
  System.Threading,
  System.Diagnostics,
  Vcl.Dialogs,
  Spring.Container;

constructor TFormHistorico.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'Historico';
  Width := 900;
  Height := 640;
  Position := poScreenCenter;
  Color := $00F6F7F9;
  Font.Name := 'Segoe UI';
  Font.Size := 9;

  HeaderPanel := TPanel.Create(Self);
  HeaderPanel.Parent := Self;
  HeaderPanel.Align := alTop;
  HeaderPanel.Height := 88;
  HeaderPanel.BevelOuter := bvNone;
  HeaderPanel.Color := $002B2118;
  HeaderPanel.ParentBackground := False;

  LblTitle := TLabel.Create(Self);
  LblTitle.Parent := HeaderPanel;
  LblTitle.Left := 28;
  LblTitle.Top := 17;
  LblTitle.Caption := 'Historico de consultas';
  LblTitle.Font.Name := 'Segoe UI Semibold';
  LblTitle.Font.Size := 17;
  LblTitle.Font.Color := clWhite;

  LblSubtitle := TLabel.Create(Self);
  LblSubtitle.Parent := HeaderPanel;
  LblSubtitle.Left := 30;
  LblSubtitle.Top := 51;
  LblSubtitle.Caption := 'Pesquisa local, exportacao CSV e insercao em lote';
  LblSubtitle.Font.Color := $00D7DCE2;

  ToolbarPanel := TPanel.Create(Self);
  ToolbarPanel.Parent := Self;
  ToolbarPanel.SetBounds(24, 112, 836, 112);
  ToolbarPanel.BevelOuter := bvNone;
  ToolbarPanel.Color := clWhite;
  ToolbarPanel.ParentBackground := False;

  LblFiltro := TLabel.Create(Self);
  LblFiltro.Parent := ToolbarPanel;
  LblFiltro.Left := 18;
  LblFiltro.Top := 14;
  LblFiltro.Caption := 'Filtrar por cidade';
  LblFiltro.Font.Style := [fsBold];
  LblFiltro.Font.Color := $00605A54;

  EdtFiltro := TEdit.Create(Self);
  EdtFiltro.Parent := ToolbarPanel;
  EdtFiltro.SetBounds(18, 38, 240, 25);
  EdtFiltro.TextHint := 'Cidade';
  EdtFiltro.OnKeyPress := EdtFiltroKeyPress;

  BtnFiltrar := TButton.Create(Self);
  BtnFiltrar.Parent := ToolbarPanel;
  BtnFiltrar.SetBounds(276, 36, 104, 29);
  BtnFiltrar.Caption := 'Filtrar';
  BtnFiltrar.OnClick := BtnFiltrarClick;

  BtnExportar := TButton.Create(Self);
  BtnExportar.Parent := ToolbarPanel;
  BtnExportar.SetBounds(400, 36, 118, 29);
  BtnExportar.Caption := 'Exportar CSV';
  BtnExportar.OnClick := BtnExportarClick;

  BtnCancelarExportacao := TButton.Create(Self);
  BtnCancelarExportacao.Parent := ToolbarPanel;
  BtnCancelarExportacao.SetBounds(536, 36, 104, 29);
  BtnCancelarExportacao.Caption := 'Cancelar';
  BtnCancelarExportacao.OnClick := BtnCancelarExportacaoClick;

  BtnDemoLote := TButton.Create(Self);
  BtnDemoLote.Parent := ToolbarPanel;
  BtnDemoLote.SetBounds(658, 36, 136, 29);
  BtnDemoLote.Caption := 'Demo lote';
  BtnDemoLote.OnClick := BtnDemoLoteClick;

  PrgExportacao := TProgressBar.Create(Self);
  PrgExportacao.Parent := ToolbarPanel;
  PrgExportacao.SetBounds(18, 78, 776, 17);
  PrgExportacao.Visible := False;

  GridPanel := TPanel.Create(Self);
  GridPanel.Parent := Self;
  GridPanel.SetBounds(24, 244, 836, 330);
  GridPanel.BevelOuter := bvNone;
  GridPanel.Color := clWhite;
  GridPanel.ParentBackground := False;

  LblDados := TLabel.Create(Self);
  LblDados.Parent := GridPanel;
  LblDados.Left := 18;
  LblDados.Top := 14;
  LblDados.Caption := 'Registros encontrados';
  LblDados.Font.Style := [fsBold];
  LblDados.Font.Color := $00605A54;

  MemoDados := TMemo.Create(Self);
  MemoDados.Parent := GridPanel;
  MemoDados.SetBounds(18, 40, 800, 270);
  MemoDados.ScrollBars := ssBoth;
  MemoDados.ReadOnly := True;
  MemoDados.WordWrap := False;
  MemoDados.Font.Name := 'Consolas';
  MemoDados.Font.Size := 9;
  MemoDados.Color := $00FBFBFB;

  FRepository := GlobalContainer.Resolve<IHistoricoRepository>;
  FExportacao := GlobalContainer.Resolve<TExportacaoCSVService>;
  CarregarDados(FRepository.Listar);
end;

destructor TFormHistorico.Destroy;
begin
  if Assigned(FExportacao) then
    FExportacao.Cancelar;
  inherited Destroy;
end;

procedure TFormHistorico.BtnCancelarExportacaoClick(Sender: TObject);
begin
  FExportacao.Cancelar;
  PrgExportacao.Visible := False;
  BtnExportar.Enabled := True;
end;

procedure TFormHistorico.BtnDemoLoteClick(Sender: TObject);
begin
  TTask.Run(
    procedure
    var
      LConsultas: TArray<TCepConsulta>;
      I: Integer;
      LTimer: TStopwatch;
      LElapsed: Int64;
    begin
      SetLength(LConsultas, 1000);
      for I := 0 to High(LConsultas) do
      begin
        LConsultas[I].CEP := Format('010%05d', [I]);
        LConsultas[I].Endereco.CEP := LConsultas[I].CEP;
        LConsultas[I].Endereco.Logradouro := 'Logradouro ' + I.ToString;
        LConsultas[I].Endereco.Bairro := 'Bairro';
        LConsultas[I].Endereco.Localidade := 'Cidade';
        LConsultas[I].Endereco.UF := 'SP';
        LConsultas[I].DataConsulta := Now;
      end;

      LTimer := TStopwatch.StartNew;
      FRepository.SalvarLote(LConsultas);
      LElapsed := LTimer.ElapsedMilliseconds;

      TThread.Queue(nil,
        procedure
        begin
          CarregarDados(FRepository.Listar);
          ShowMessage(Format('1000 registros inseridos em %d ms', [LElapsed]));
        end);
    end);
end;

procedure TFormHistorico.BtnExportarClick(Sender: TObject);
begin
  BtnExportar.Enabled := False;
  PrgExportacao.Position := 0;
  PrgExportacao.Visible := True;

  FExportacao.ExportarAsync('',
    procedure(AProgresso: TProgressoExportacao)
    begin
      PrgExportacao.Position := AProgresso.Percentual;
    end,
    procedure(AResultado: TExportacaoResultado)
    begin
      PrgExportacao.Visible := False;
      BtnExportar.Enabled := True;
      if AResultado.Sucesso then
        ShowMessage(Format('Arquivo exportado: %s'#13#10'Total: %d',
          [AResultado.CaminhoArquivo, AResultado.TotalRegistros]))
      else
        ShowMessage(AResultado.MensagemErro);
    end);
end;

procedure TFormHistorico.BtnFiltrarClick(Sender: TObject);
var
  LFiltro: string;
begin
  LFiltro := Trim(EdtFiltro.Text);
  if LFiltro.IsEmpty then
    CarregarDados(FRepository.Listar)
  else
    CarregarDados(FRepository.PesquisarPorCidade(LFiltro));
end;

procedure TFormHistorico.EdtFiltroKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    BtnFiltrarClick(BtnFiltrar);
  end;
end;

procedure TFormHistorico.CarregarDados(const AConsultas: TArray<TCepConsulta>);
var
  LConsulta: TCepConsulta;
begin
  MemoDados.Lines.BeginUpdate;
  try
    MemoDados.Clear;
    MemoDados.Lines.Add('CEP       | Logradouro                              | Cidade/UF       | Data');
    MemoDados.Lines.Add(StringOfChar('-', 92));
    for LConsulta in AConsultas do
      MemoDados.Lines.Add(Format('%-9s | %-39s | %-15s | %s',
        [LConsulta.CEP,
         Copy(LConsulta.Endereco.Logradouro, 1, 39),
         Copy(LConsulta.Endereco.Localidade + '/' + LConsulta.Endereco.UF, 1, 15),
         DateTimeToStr(LConsulta.DataConsulta)]));
  finally
    MemoDados.Lines.EndUpdate;
  end;
end;

end.
