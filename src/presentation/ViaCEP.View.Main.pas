unit ViaCEP.View.Main;

interface

uses
  System.Classes,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.Controls,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  ViaCEP.Domain.Entities,
  ViaCEP.Domain.Interfaces;

type
  TFormMain = class(TForm)
  private
    FUseCase: IConsultaCEPUseCase;
    EdtCep: TEdit;
    BtnBuscar: TButton;
    BtnHistorico: TButton;
    HeaderPanel: TPanel;
    SearchPanel: TPanel;
    ResultPanel: TPanel;
    LogPanel: TPanel;
    LblTitle: TLabel;
    LblSubtitle: TLabel;
    LblCep: TLabel;
    LblResultadoTitulo: TLabel;
    LblLogTitulo: TLabel;
    LblStatus: TLabel;
    MemoResultado: TMemo;
    MemoLog: TMemo;
    procedure BtnBuscarClick(Sender: TObject);
    procedure BtnHistoricoClick(Sender: TObject);
    procedure EdtCepKeyPress(Sender: TObject; var Key: Char);
    procedure LimparResultado;
    procedure SetBusy(const AValue: Boolean);
    procedure SetStatus(const ATexto: string);
    procedure AddLog(const ATexto: string);
    procedure AtualizarResultado(const AEndereco: TEndereco);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  FormMain: TFormMain;

implementation

uses
  System.SysUtils,
  Spring.Container,
  ViaCEP.View.Historico;

constructor TFormMain.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'ViaCEP Explorer';
  Width := 900;
  Height := 680;
  Position := poScreenCenter;
  Color := $00F6F7F9;
  Font.Name := 'Segoe UI';
  Font.Size := 9;

  HeaderPanel := TPanel.Create(Self);
  HeaderPanel.Parent := Self;
  HeaderPanel.SetBounds(0, 0, 900, 96);
  HeaderPanel.Align := alTop;
  HeaderPanel.BevelOuter := bvNone;
  HeaderPanel.Color := $002B2118;
  HeaderPanel.ParentBackground := False;

  LblTitle := TLabel.Create(Self);
  LblTitle.Parent := HeaderPanel;
  LblTitle.Left := 28;
  LblTitle.Top := 18;
  LblTitle.Caption := 'ViaCEP Explorer';
  LblTitle.Font.Name := 'Segoe UI Semibold';
  LblTitle.Font.Size := 18;
  LblTitle.Font.Color := clWhite;

  LblSubtitle := TLabel.Create(Self);
  LblSubtitle.Parent := HeaderPanel;
  LblSubtitle.Left := 30;
  LblSubtitle.Top := 54;
  LblSubtitle.Caption := 'Consulta de CEP, historico local e log de integracao';
  LblSubtitle.Font.Color := $00D7DCE2;

  SearchPanel := TPanel.Create(Self);
  SearchPanel.Parent := Self;
  SearchPanel.SetBounds(24, 120, 836, 92);
  SearchPanel.BevelOuter := bvNone;
  SearchPanel.Color := clWhite;
  SearchPanel.ParentBackground := False;

  LblCep := TLabel.Create(Self);
  LblCep.Parent := SearchPanel;
  LblCep.Left := 18;
  LblCep.Top := 14;
  LblCep.Caption := 'CEP';
  LblCep.Font.Style := [fsBold];
  LblCep.Font.Color := $00605A54;

  EdtCep := TEdit.Create(Self);
  EdtCep.Parent := SearchPanel;
  EdtCep.SetBounds(18, 38, 180, 25);
  EdtCep.TextHint := 'Digite somente numeros';
  EdtCep.Font.Size := 10;
  EdtCep.OnKeyPress := EdtCepKeyPress;

  BtnBuscar := TButton.Create(Self);
  BtnBuscar.Parent := SearchPanel;
  BtnBuscar.SetBounds(216, 36, 120, 29);
  BtnBuscar.Caption := 'Buscar';
  BtnBuscar.OnClick := BtnBuscarClick;

  BtnHistorico := TButton.Create(Self);
  BtnHistorico.Parent := SearchPanel;
  BtnHistorico.SetBounds(350, 36, 120, 29);
  BtnHistorico.Caption := 'Historico';
  BtnHistorico.OnClick := BtnHistoricoClick;

  LblStatus := TLabel.Create(Self);
  LblStatus.Parent := SearchPanel;
  LblStatus.SetBounds(500, 42, 300, 21);
  LblStatus.Font.Color := $00605A54;

  ResultPanel := TPanel.Create(Self);
  ResultPanel.Parent := Self;
  ResultPanel.SetBounds(24, 228, 836, 176);
  ResultPanel.BevelOuter := bvNone;
  ResultPanel.Color := clWhite;
  ResultPanel.ParentBackground := False;

  LblResultadoTitulo := TLabel.Create(Self);
  LblResultadoTitulo.Parent := ResultPanel;
  LblResultadoTitulo.Left := 18;
  LblResultadoTitulo.Top := 14;
  LblResultadoTitulo.Caption := 'Endereco encontrado';
  LblResultadoTitulo.Font.Style := [fsBold];
  LblResultadoTitulo.Font.Color := $00605A54;

  MemoResultado := TMemo.Create(Self);
  MemoResultado.Parent := ResultPanel;
  MemoResultado.SetBounds(18, 42, 800, 112);
  MemoResultado.ReadOnly := True;
  MemoResultado.ScrollBars := ssVertical;
  MemoResultado.WordWrap := True;
  MemoResultado.Font.Name := 'Segoe UI';
  MemoResultado.Font.Size := 11;
  MemoResultado.Font.Color := $002D2D2D;
  MemoResultado.Color := $00FBFBFB;

  LogPanel := TPanel.Create(Self);
  LogPanel.Parent := Self;
  LogPanel.SetBounds(24, 420, 836, 200);
  LogPanel.BevelOuter := bvNone;
  LogPanel.Color := clWhite;
  LogPanel.ParentBackground := False;

  LblLogTitulo := TLabel.Create(Self);
  LblLogTitulo.Parent := LogPanel;
  LblLogTitulo.Left := 18;
  LblLogTitulo.Top := 14;
  LblLogTitulo.Caption := 'Log de integracao';
  LblLogTitulo.Font.Style := [fsBold];
  LblLogTitulo.Font.Color := $00605A54;

  MemoLog := TMemo.Create(Self);
  MemoLog.Parent := LogPanel;
  MemoLog.SetBounds(18, 40, 800, 140);
  MemoLog.ReadOnly := True;
  MemoLog.ScrollBars := ssBoth;
  MemoLog.WordWrap := False;
  MemoLog.Font.Name := 'Consolas';
  MemoLog.Font.Size := 9;
  MemoLog.Color := $00FBFBFB;

  FUseCase := GlobalContainer.Resolve<IConsultaCEPUseCase>;
end;

destructor TFormMain.Destroy;
begin
  if Assigned(FUseCase) then
    FUseCase.Cancelar;
  inherited Destroy;
end;

procedure TFormMain.AddLog(const ATexto: string);
begin
  MemoLog.Lines.Add(ATexto);
  MemoLog.Lines.Add('');
  MemoLog.SelStart := Length(MemoLog.Text);
end;

procedure TFormMain.AtualizarResultado(const AEndereco: TEndereco);
begin
  MemoResultado.Lines.Text :=
    'CEP: ' + AEndereco.CEP + sLineBreak +
    'Logradouro: ' + AEndereco.Logradouro + sLineBreak +
    'Complemento: ' + AEndereco.Complemento + sLineBreak +
    'Bairro: ' + AEndereco.Bairro + sLineBreak +
    'Cidade/UF: ' + AEndereco.Localidade + '/' + AEndereco.UF + sLineBreak +
    'IBGE: ' + AEndereco.IBGE + sLineBreak +
    'DDD: ' + AEndereco.DDD;
end;

procedure TFormMain.BtnBuscarClick(Sender: TObject);
begin
  LimparResultado;
  MemoLog.Clear;
  SetBusy(True);
  SetStatus('Consultando...');
  AddLog(FormatDateTime('hh:nn:ss.zzz', Now) + ' Botao Buscar acionado.');

  FUseCase.Executar(EdtCep.Text,
    procedure(AEndereco: TEndereco)
    begin
      SetBusy(False);
      SetStatus('Consulta concluida');
      AtualizarResultado(AEndereco);
    end,
    procedure(AMensagem: string)
    begin
      SetBusy(False);
      SetStatus(AMensagem);
    end,
    procedure(AMensagem: string)
    begin
      AddLog(AMensagem);
    end);
end;

procedure TFormMain.BtnHistoricoClick(Sender: TObject);
var
  LForm: TFormHistorico;
begin
  LForm := TFormHistorico.Create(Self);
  try
    LForm.ShowModal;
  finally
    LForm.Free;
  end;
end;

procedure TFormMain.EdtCepKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    BtnBuscarClick(BtnBuscar);
  end;
end;

procedure TFormMain.LimparResultado;
begin
  MemoResultado.Clear;
end;

procedure TFormMain.SetBusy(const AValue: Boolean);
begin
  BtnBuscar.Enabled := not AValue;
end;

procedure TFormMain.SetStatus(const ATexto: string);
begin
  LblStatus.Caption := ATexto;
end;

end.
