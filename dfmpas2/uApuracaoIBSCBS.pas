unit uApuracaoIBSCBS;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, System.DateUtils, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.Grids, Vcl.DBCtrls,
  BaseDBFormFdac, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS,
  FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Stan.Async,
  FireDAC.DApt, FireDAC.Phys.FBDef, FireDAC.UI.Intf, FireDAC.VCLUI.Wait,
  FireDAC.VCLUI.Error, FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Phys,
  FireDAC.Phys.FB, FireDAC.Comp.Client, Data.DB, FireDAC.Comp.UI,
  FireDAC.Phys.IBBase, FireDAC.Comp.DataSet, cxClasses, cxLocalization,
  ACBrBase, ACBrEnterTab, cxGraphics, cxControls, cxLookAndFeels,
  cxLookAndFeelPainters, cxStyles, cxCustomData, cxFilter, cxData,
  cxDataStorage, cxEdit, cxNavigator, cxDBData, cxGridCustomTableView,
  cxGridTableView, cxGridDBTableView, cxGridLevel, cxGridCustomView,
  cxGrid, dxSkinsCore, dxSkinBlack, dxSkinBlue, dxSkinBlueprint, dxSkinCaramel,
  dxSkinCoffee, dxSkinDarkRoom, dxSkinDarkSide, dxSkinDevExpressDarkStyle,
  dxSkinDevExpressStyle, dxSkinFoggy, dxSkinGlassOceans, dxSkinHighContrast,
  dxSkiniMaginary, dxSkinLilian, dxSkinLiquidSky, dxSkinLondonLiquidSky,
  dxSkinMcSkin, dxSkinMetropolis, dxSkinMetropolisDark, dxSkinMoneyTwins,
  dxSkinOffice2007Black, dxSkinOffice2007Blue, dxSkinOffice2007Green,
  dxSkinOffice2007Pink, dxSkinOffice2007Silver, dxSkinOffice2010Black,
  dxSkinOffice2010Blue, dxSkinOffice2010Silver, dxSkinOffice2013DarkGray,
  dxSkinOffice2013LightGray, dxSkinOffice2013White, dxSkinOffice2016Colorful,
  dxSkinOffice2016Dark, dxSkinPumpkin, dxSkinSeven, dxSkinSevenClassic,
  dxSkinSharp, dxSkinSharpPlus, dxSkinSilver, dxSkinSpringTime, dxSkinStardust,
  dxSkinSummer2008, dxSkinTheAsphaltWorld, dxSkinTheBezier,
  dxSkinsDefaultPainters, dxSkinValentine, dxSkinVisualStudio2013Blue,
  dxSkinVisualStudio2013Dark, dxSkinVisualStudio2013Light, dxSkinVS2010,
  dxSkinWhiteprint, dxSkinXmas2008Blue,
  cxDataControllerConditionalFormattingRulesManagerDialog, Vcl.Mask;

type
  TfrmApuracaoIBSCBS = class(TfrmBaseDBFDAC)
    pnlCabecalho: TPanel;
    lblTitulo: TLabel;
    lblEmpresa: TLabel;
    btnApropriar: TButton;
    btnAtualizar: TButton;
    btnSair: TButton;
    pnlFiltros: TPanel;
    lblMes: TLabel;
    lblAno: TLabel;
    lblTributo: TLabel;
    lblNatureza: TLabel;
    lblSituacao: TLabel;
    lblOrigem: TLabel;
    lblComponente: TLabel;
    cbMes: TComboBox;
    cbAno: TComboBox;
    cbTributo: TComboBox;
    cbNatureza: TComboBox;
    cbSituacao: TComboBox;
    cbOrigem: TComboBox;
    cbComponente: TComboBox;
    btnConsultar: TButton;
    btnLimpar: TButton;
    pnlResumo: TPanel;
    pnlIndicadores: TPanel;
    pnlDebitos: TPanel;
    lblDebitosTitulo: TLabel;
    lblDebitosValor: TLabel;
    pnlCreditos: TPanel;
    lblCreditosTitulo: TLabel;
    lblCreditosValor: TLabel;
    pnlSaldo: TPanel;
    lblSaldoTitulo: TLabel;
    lblSaldoValor: TLabel;
    pnlRegistros: TPanel;
    lblRegistrosTitulo: TLabel;
    lblRegistrosValor: TLabel;
    pnlMatriz: TPanel;
    lblMatrizTitulo: TLabel;
    sgResumo: TStringGrid;
    pnlConteudo: TPanel;
    lblLancamentos: TLabel;
    grdLancamentos: TcxGrid;
    tvLancamentos: TcxGridDBTableView;
    lvLancamentos: TcxGridLevel;
    colRegistro: TcxGridDBColumn;
    colCompetencia: TcxGridDBColumn;
    colDataDocumento: TcxGridDBColumn;
    colFonte: TcxGridDBColumn;
    colDocumento: TcxGridDBColumn;
    colParticipante: TcxGridDBColumn;
    colItem: TcxGridDBColumn;
    colTributo: TcxGridDBColumn;
    colComponente: TcxGridDBColumn;
    colNatureza: TcxGridDBColumn;
    colOrigem: TcxGridDBColumn;
    colSituacao: TcxGridDBColumn;
    colBaseCalculo: TcxGridDBColumn;
    colAliquota: TcxGridDBColumn;
    colValorTributo: TcxGridDBColumn;
    pgcDetalhes: TPageControl;
    tsDetalhes: TTabSheet;
    tsHistorico: TTabSheet;
    gbDocumento: TGroupBox;
    lblDetCompetencia: TLabel;
    lblDetFonte: TLabel;
    lblDetDocumento: TLabel;
    lblDetItem: TLabel;
    lblDetParticipante: TLabel;
    lblDetChave: TLabel;
    edtCompetencia: TDBEdit;
    edtFonte: TDBEdit;
    edtDocumento: TDBEdit;
    edtItem: TDBEdit;
    edtParticipante: TDBEdit;
    edtChave: TDBEdit;
    gbFiscal: TGroupBox;
    lblDetCst: TLabel;
    lblDetClassificacao: TLabel;
    lblDetBase: TLabel;
    lblDetAliquota: TLabel;
    lblDetValor: TLabel;
    lblDetNatureza: TLabel;
    lblDetSituacao: TLabel;
    lblDetComponente: TLabel;
    edtCst: TDBEdit;
    edtClassificacao: TDBEdit;
    edtBase: TDBEdit;
    edtAliquota: TDBEdit;
    edtValor: TDBEdit;
    edtNatureza: TDBEdit;
    edtSituacao: TDBEdit;
    edtComponente: TDBEdit;
    grdHistorico: TcxGrid;
    tvHistorico: TcxGridDBTableView;
    lvHistorico: TcxGridLevel;
    colHistData: TcxGridDBColumn;
    colHistSituacaoAnterior: TcxGridDBColumn;
    colHistSituacaoNova: TcxGridDBColumn;
    colHistOrigem: TcxGridDBColumn;
    colHistJustificativa: TcxGridDBColumn;
    colHistUsuario: TcxGridDBColumn;
    qResumo: TFDQuery;
    qLancamentos: TFDQuery;
    qHistorico: TFDQuery;
    dsLancamentos: TDataSource;
    dsHistorico: TDataSource;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormResize(Sender: TObject);
    procedure btnApropriarClick(Sender: TObject);
    procedure btnConsultarClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
    procedure cbNaturezaChange(Sender: TObject);
    procedure qLancamentosAfterScroll(DataSet: TDataSet);
  private
    procedure AplicarParametros(const AQuery: TFDQuery);
    procedure AtualizarMatriz;
    procedure AtualizarResumo;
    procedure AtualizarSituacoes;
    procedure CarregarHistorico;
    procedure ConfigurarCombos;
    procedure ConfigurarConsultas;
    procedure LimparResultados;
    function CodigoSelecionado(const ACombo: TComboBox): string;
    function CompetenciaSelecionada: string;
  public
  end;

var
  frmApuracaoIBSCBS: TfrmApuracaoIBSCBS;

implementation

{$R *.dfm}

uses
  InicioDB,
  uDebCredIbsCbs;

procedure TfrmApuracaoIBSCBS.AplicarParametros(const AQuery: TFDQuery);
begin
  AQuery.ParamByName('EMP_CODIGO').AsString :=
    Trim(DBInicio.Empresa.EMP_CODIGO);
  AQuery.ParamByName('COMPETENCIA').AsString := CompetenciaSelecionada;
  AQuery.ParamByName('TRIBUTO').AsString := CodigoSelecionado(cbTributo);
  AQuery.ParamByName('NATUREZA').AsString := CodigoSelecionado(cbNatureza);
  AQuery.ParamByName('SITUACAO').AsString := CodigoSelecionado(cbSituacao);
  AQuery.ParamByName('ORIGEM').AsString := CodigoSelecionado(cbOrigem);
  AQuery.ParamByName('COMPONENTE').AsString :=
    CodigoSelecionado(cbComponente);
end;

procedure TfrmApuracaoIBSCBS.AtualizarMatriz;
var
  Coluna: Integer;
begin
  sgResumo.Cells[0, 0] := '';
  sgResumo.Cells[1, 0] := 'IBS UF';
  sgResumo.Cells[2, 0] := 'IBS Mun.';
  sgResumo.Cells[3, 0] := 'IBS Agreg.';
  sgResumo.Cells[4, 0] := 'CBS';
  sgResumo.Cells[5, 0] := 'Total';
  sgResumo.Cells[0, 1] := 'Debitos';
  sgResumo.Cells[0, 2] := 'Creditos';
  sgResumo.Cells[0, 3] := 'Saldo';

  for Coluna := 1 to 5 do
  begin
    sgResumo.Cells[Coluna, 1] := '0,00';
    sgResumo.Cells[Coluna, 2] := '0,00';
    sgResumo.Cells[Coluna, 3] := '0,00';
  end;
end;

procedure TfrmApuracaoIBSCBS.AtualizarResumo;
var
  Creditos: array[0..3] of Currency;
  Debitos: array[0..3] of Currency;
  Coluna: Integer;
  IndiceTributo: Integer;
  Quantidade: Integer;
  TotalCreditos: Currency;
  TotalDebitos: Currency;
begin
  for Coluna := 0 to 3 do
  begin
    Creditos[Coluna] := 0;
    Debitos[Coluna] := 0;
  end;
  Quantidade := 0;

  qResumo.First;
  while not qResumo.Eof do
  begin
    case qResumo.FieldByName('IBL_TRIBUTO').AsString[1] of
      'U': IndiceTributo := 0;
      'M': IndiceTributo := 1;
      'I': IndiceTributo := 2;
    else
      IndiceTributo := 3;
    end;

    if qResumo.FieldByName('IBL_NATUREZA').AsString = 'D' then
      Debitos[IndiceTributo] :=
        qResumo.FieldByName('TOTAL').AsCurrency
    else
      Creditos[IndiceTributo] :=
        qResumo.FieldByName('TOTAL').AsCurrency;

    Inc(Quantidade, qResumo.FieldByName('QUANTIDADE').AsInteger);
    qResumo.Next;
  end;

  TotalDebitos := 0;
  TotalCreditos := 0;
  for Coluna := 0 to 3 do
  begin
    TotalDebitos := TotalDebitos + Debitos[Coluna];
    TotalCreditos := TotalCreditos + Creditos[Coluna];
    sgResumo.Cells[Coluna + 1, 1] :=
      FormatFloat('#,##0.00', Debitos[Coluna]);
    sgResumo.Cells[Coluna + 1, 2] :=
      FormatFloat('#,##0.00', Creditos[Coluna]);
    sgResumo.Cells[Coluna + 1, 3] :=
      FormatFloat('#,##0.00', Debitos[Coluna] - Creditos[Coluna]);
  end;

  sgResumo.Cells[5, 1] := FormatFloat('#,##0.00', TotalDebitos);
  sgResumo.Cells[5, 2] := FormatFloat('#,##0.00', TotalCreditos);
  sgResumo.Cells[5, 3] :=
    FormatFloat('#,##0.00', TotalDebitos - TotalCreditos);
  lblDebitosValor.Caption := FormatFloat('R$ #,##0.00', TotalDebitos);
  lblCreditosValor.Caption := FormatFloat('R$ #,##0.00', TotalCreditos);
  lblSaldoValor.Caption :=
    FormatFloat('R$ #,##0.00', TotalDebitos - TotalCreditos);
  lblRegistrosValor.Caption := IntToStr(Quantidade);
end;

procedure TfrmApuracaoIBSCBS.AtualizarSituacoes;
var
  Natureza: string;
begin
  Natureza := CodigoSelecionado(cbNatureza);
  cbSituacao.Items.BeginUpdate;
  try
    cbSituacao.Items.Clear;
    cbSituacao.Items.Add('Todas');
    if Natureza = 'D' then
    begin
      cbSituacao.Items.Add('P - Pendente');
      cbSituacao.Items.Add('E - Extinto');
      cbSituacao.Items.Add('A - Anulado');
    end
    else if Natureza = 'C' then
    begin
      cbSituacao.Items.Add('A - A apropriar');
      cbSituacao.Items.Add('P - Apropriado');
      cbSituacao.Items.Add('U - Utilizado');
      cbSituacao.Items.Add('E - Estornado');
    end
    else
    begin
      cbSituacao.Items.Add('A - A apropriar / Anulado');
      cbSituacao.Items.Add('P - Apropriado / Pendente');
      cbSituacao.Items.Add('U - Utilizado');
      cbSituacao.Items.Add('E - Estornado / Extinto');
    end;
    cbSituacao.ItemIndex := 0;
  finally
    cbSituacao.Items.EndUpdate;
  end;
end;

procedure TfrmApuracaoIBSCBS.btnApropriarClick(Sender: TObject);
var
  I: Integer;
  Lancamentos: array of Integer;
  Quantidade: Integer;
begin
  Quantidade := tvLancamentos.Controller.SelectedRecordCount;
  if Quantidade = 0 then
  begin
    MessageDlg('Selecione ao menos um credito para apropriar.',
      mtWarning, [mbOK], 0);
    Exit;
  end;

  SetLength(Lancamentos, Quantidade);
  Quantidade := 0;
  for I := 0 to tvLancamentos.Controller.SelectedRecordCount - 1 do
    if tvLancamentos.Controller.SelectedRecords[I].IsData and
       not VarIsNull(
         tvLancamentos.Controller.SelectedRecords[I].Values[
           colRegistro.Index]) then
    begin
      Lancamentos[Quantidade] :=
        tvLancamentos.Controller.SelectedRecords[I].Values[
          colRegistro.Index];
      Inc(Quantidade);
    end;
  SetLength(Lancamentos, Quantidade);

  if Quantidade = 0 then
  begin
    MessageDlg('A selecao nao possui lancamentos validos para apropriar.',
      mtWarning, [mbOK], 0);
    Exit;
  end;

  if MessageDlg(
       Format('Confirma a apropriacao de %d credito(s) selecionado(s)?',
         [Quantidade]),
       mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Screen.Cursor := crHourGlass;
  btnApropriar.Enabled := False;
  try
    TDebCredIbsCbs.ApropriarCreditos(Lancamentos);
    btnConsultarClick(nil);
    MessageDlg(
      Format('%d credito(s) apropriado(s) com sucesso.', [Quantidade]),
      mtInformation, [mbOK], 0);
  finally
    btnApropriar.Enabled := True;
    Screen.Cursor := crDefault;
  end;
end;

procedure TfrmApuracaoIBSCBS.btnConsultarClick(Sender: TObject);
begin
  if CompetenciaSelecionada = '' then
    raise Exception.Create('Informe uma competencia valida para a consulta.');

  Screen.Cursor := crHourGlass;
  btnConsultar.Enabled := False;
  try
    try
      qHistorico.Close;
      qLancamentos.Close;
      qResumo.Close;

      AplicarParametros(qResumo);
      qResumo.Open;
      AtualizarResumo;

      AplicarParametros(qLancamentos);
      qLancamentos.Open;

      if qLancamentos.IsEmpty then
        lblLancamentos.Caption :=
          'Lancamentos - nenhum registro encontrado para os filtros informados'
      else
        lblLancamentos.Caption := 'Lancamentos';
    except
      on E: Exception do
      begin
        LimparResultados;
        raise Exception.CreateFmt(
          'Nao foi possivel consultar a apuracao do IBS/CBS: %s',
          [E.Message]);
      end;
    end;
  finally
    btnConsultar.Enabled := True;
    Screen.Cursor := crDefault;
  end;
end;

procedure TfrmApuracaoIBSCBS.btnLimparClick(Sender: TObject);
begin
  cbTributo.ItemIndex := 0;
  cbNatureza.ItemIndex := 0;
  cbOrigem.ItemIndex := 0;
  cbComponente.ItemIndex := 0;
  AtualizarSituacoes;
  LimparResultados;
end;

procedure TfrmApuracaoIBSCBS.btnSairClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmApuracaoIBSCBS.CarregarHistorico;
begin
  qHistorico.Close;
  if not qLancamentos.Active or qLancamentos.IsEmpty then
    Exit;

  qHistorico.ParamByName('IBL_REGISTRO').AsInteger :=
    qLancamentos.FieldByName('IBL_REGISTRO').AsInteger;
  qHistorico.Open;
end;

procedure TfrmApuracaoIBSCBS.cbNaturezaChange(Sender: TObject);
begin
  AtualizarSituacoes;
end;

function TfrmApuracaoIBSCBS.CodigoSelecionado(
  const ACombo: TComboBox): string;
var
  Separador: Integer;
begin
  Result := '';
  if ACombo.ItemIndex <= 0 then
    Exit;

  Result := ACombo.Items[ACombo.ItemIndex];
  Separador := Pos(' - ', Result);
  if Separador > 0 then
    Result := Copy(Result, 1, Separador - 1);
end;

function TfrmApuracaoIBSCBS.CompetenciaSelecionada: string;
begin
  Result := '';
  if (cbMes.ItemIndex < 0) or (cbAno.ItemIndex < 0) then
    Exit;

  Result := Format('%s-%.2d',
    [cbAno.Items[cbAno.ItemIndex], cbMes.ItemIndex + 1]);
end;

procedure TfrmApuracaoIBSCBS.ConfigurarCombos;
var
  Ano: Integer;
begin
  cbMes.Items.Add('Janeiro');
  cbMes.Items.Add('Fevereiro');
  cbMes.Items.Add('Marco');
  cbMes.Items.Add('Abril');
  cbMes.Items.Add('Maio');
  cbMes.Items.Add('Junho');
  cbMes.Items.Add('Julho');
  cbMes.Items.Add('Agosto');
  cbMes.Items.Add('Setembro');
  cbMes.Items.Add('Outubro');
  cbMes.Items.Add('Novembro');
  cbMes.Items.Add('Dezembro');

  for Ano := YearOf(Date) - 5 to YearOf(Date) + 5 do
    cbAno.Items.Add(IntToStr(Ano));

  cbTributo.Items.Add('Todos');
  cbTributo.Items.Add('U - IBS UF');
  cbTributo.Items.Add('M - IBS Municipio');
  cbTributo.Items.Add('I - IBS agregado');
  cbTributo.Items.Add('C - CBS');

  cbNatureza.Items.Add('Todas');
  cbNatureza.Items.Add('D - Debito');
  cbNatureza.Items.Add('C - Credito');

  cbOrigem.Items.Add('Todas');
  cbOrigem.Items.Add('VEN - Venda');
  cbOrigem.Items.Add('COM - Compra');
  cbOrigem.Items.Add('DVS - Devolucao de venda');
  cbOrigem.Items.Add('DVC - Devolucao de compra');
  cbOrigem.Items.Add('NCR - Nota de credito');
  cbOrigem.Items.Add('NDB - Nota de debito');
  cbOrigem.Items.Add('EST - Estorno');
  cbOrigem.Items.Add('CAR - Carga inicial');
  cbOrigem.Items.Add('IMP - Importacao');

  cbComponente.Items.Add('Todos');
  cbComponente.Items.Add('RG - Regular');
  cbComponente.Items.Add('TC - Transferencia de credito');
  cbComponente.Items.Add('AC - Ajuste de competencia');
  cbComponente.Items.Add('EC - Estorno de credito');
  cbComponente.Items.Add('CP - Credito presumido');
  cbComponente.Items.Add('ZF - Zona Franca de Manaus');
  cbComponente.Items.Add('MO - Monofasico');

  cbTributo.ItemIndex := 0;
  cbNatureza.ItemIndex := 0;
  cbOrigem.ItemIndex := 0;
  cbComponente.ItemIndex := 0;
  AtualizarSituacoes;
end;

procedure TfrmApuracaoIBSCBS.ConfigurarConsultas;
const
  FILTROS =
    ' WHERE IDI.EMP_CODIGO = :EMP_CODIGO ' +
    '   AND IDI.IDI_COMPETENCIA = :COMPETENCIA ' +
    '   AND (:TRIBUTO = '''' OR IBL.IBL_TRIBUTO = :TRIBUTO) ' +
    '   AND (:NATUREZA = '''' OR IBL.IBL_NATUREZA = :NATUREZA) ' +
    '   AND (:SITUACAO = '''' OR IBL.IBL_SITUACAO = :SITUACAO) ' +
    '   AND (:ORIGEM = '''' OR IBL.IBL_ORIGEM = :ORIGEM) ' +
    '   AND (:COMPONENTE = '''' OR IBL.IBL_COMPONENTE = :COMPONENTE) ';
begin
  qResumo.SQL.Text :=
    'SELECT IBL.IBL_NATUREZA, IBL.IBL_TRIBUTO, ' +
    '       SUM(IBL.IBL_VALOR_TRIBUTO) AS TOTAL, COUNT(*) AS QUANTIDADE ' +
    'FROM IBSCBS_DOCUMENTO_ITEM IDI ' +
    'JOIN IBSCBS_LANCAMENTO IBL ON IBL.IDI_REGISTRO = IDI.IDI_REGISTRO ' +
    FILTROS +
    'GROUP BY IBL.IBL_NATUREZA, IBL.IBL_TRIBUTO';

  qLancamentos.SQL.Text :=
    'SELECT IBL.IBL_REGISTRO, IDI.IDI_REGISTRO, IDI.IDI_COMPETENCIA, ' +
    '       IDI.IDI_DATA_DOCUMENTO, IDI.IDI_TIPO_FONTE, ' +
    '       CASE IDI.IDI_TIPO_FONTE ' +
    '         WHEN ''S'' THEN ''Saida'' WHEN ''E'' THEN ''Entrada'' ' +
    '         WHEN ''I'' THEN ''Importacao'' ELSE ''Ajuste'' END ' +
    '         AS TIPO_FONTE_DESC, ' +
    '       COALESCE(NF.NF_NOTANUMBER, ' +
    '                ENF.ENF_NOTANUMBER, ' +
    '                CAST(IDI.IDI_ENF_REGISTRO AS VARCHAR(20)), ' +
    '                IDI.IDI_CHAVE_ACESSO) AS DOCUMENTO, ' +
    '       COALESCE(IDI.CLI_CODIGO || '' - '' || CLI.CLI_RAZAO, ' +
    '                IDI.CLI_CODIGO, ' +
    '                IDI.FOR_CODIGO || '' - '' || FORN.FOR_RAZAO, ' +
    '                IDI.FOR_CODIGO, '''') AS PARTICIPANTE, ' +
    '       IDI.IDI_CHAVE_ACESSO, IDI.IDI_NUMERO_ITEM, IDI.IDI_CST, ' +
    '       IDI.IDI_CCLASSTRIB, IDI.IDI_QUANTIDADE, ' +
    '       COALESCE(IBL.IBL_BASE_CALCULO, IDI.IDI_BASE_CALCULO) ' +
    '         AS BASE_CALCULO, ' +
    '       IBL.IBL_TRIBUTO, ' +
    '       CASE IBL.IBL_TRIBUTO WHEN ''U'' THEN ''IBS UF'' ' +
    '         WHEN ''M'' THEN ''IBS Municipio'' ' +
    '         WHEN ''I'' THEN ''IBS agregado'' ELSE ''CBS'' END ' +
    '         AS TRIBUTO_DESC, ' +
    '       IBL.IBL_COMPONENTE, ' +
    '       CASE IBL.IBL_COMPONENTE WHEN ''RG'' THEN ''Regular'' ' +
    '         WHEN ''TC'' THEN ''Transferencia'' ' +
    '         WHEN ''AC'' THEN ''Ajuste competencia'' ' +
    '         WHEN ''EC'' THEN ''Estorno credito'' ' +
    '         WHEN ''CP'' THEN ''Credito presumido'' ' +
    '         WHEN ''ZF'' THEN ''ZFM'' ELSE ''Monofasico'' END ' +
    '         AS COMPONENTE_DESC, ' +
    '       IBL.IBL_NATUREZA, ' +
    '       CASE IBL.IBL_NATUREZA WHEN ''D'' THEN ''Debito'' ' +
    '         ELSE ''Credito'' END AS NATUREZA_DESC, ' +
    '       IBL.IBL_ORIGEM, ' +
    '       CASE IBL.IBL_ORIGEM WHEN ''VEN'' THEN ''Venda'' ' +
    '         WHEN ''COM'' THEN ''Compra'' WHEN ''DVS'' THEN ''Dev. venda'' ' +
    '         WHEN ''DVC'' THEN ''Dev. compra'' WHEN ''NCR'' THEN ''Nota credito'' ' +
    '         WHEN ''NDB'' THEN ''Nota debito'' WHEN ''EST'' THEN ''Estorno'' ' +
    '         WHEN ''CAR'' THEN ''Carga inicial'' ELSE ''Importacao'' END ' +
    '         AS ORIGEM_DESC, ' +
    '       IBL.IBL_SITUACAO, ' +
    '       CASE WHEN IBL.IBL_NATUREZA = ''D'' THEN ' +
    '         CASE IBL.IBL_SITUACAO WHEN ''P'' THEN ''Pendente'' ' +
    '           WHEN ''E'' THEN ''Extinto'' ELSE ''Anulado'' END ' +
    '       ELSE CASE IBL.IBL_SITUACAO WHEN ''A'' THEN ''A apropriar'' ' +
    '           WHEN ''P'' THEN ''Apropriado'' WHEN ''U'' THEN ''Utilizado'' ' +
    '           ELSE ''Estornado'' END END AS SITUACAO_DESC, ' +
    '       IBL.IBL_ALIQUOTA, IBL.IBL_PERC_DIFERIMENTO, ' +
    '       IBL.IBL_VALOR_DIFERIMENTO, IBL.IBL_VALOR_DEV_TRIBUTO, ' +
    '       IBL.IBL_PERC_REDUCAO_ALIQ, IBL.IBL_ALIQUOTA_EFETIVA, ' +
    '       IBL.IBL_COD_CRED_PRES, IBL.IBL_VALOR_COND_SUSPENSIVA, ' +
    '       IBL.IBL_VALOR_TRIBUTO, IBL.IBL_DATA_INCLUSAO, IBL.USU_CODIGO ' +
    'FROM IBSCBS_DOCUMENTO_ITEM IDI ' +
    'JOIN IBSCBS_LANCAMENTO IBL ON IBL.IDI_REGISTRO = IDI.IDI_REGISTRO ' +
    'LEFT JOIN NF0001 NF ON NF.NF_REGISTRO = IDI.IDI_NF_REGISTRO ' +
    '                   AND NF.EMP_CODIGO = IDI.EMP_CODIGO ' +
    'LEFT JOIN ENF0001 ENF ON ENF.ENF_REGISTRO = IDI.IDI_ENF_REGISTRO ' +
    '                     AND ENF.EMP_CODIGO = IDI.EMP_CODIGO ' +
    'LEFT JOIN CLI0000 CLI ON CLI.CLI_CODIGO = IDI.CLI_CODIGO ' +
    'LEFT JOIN FOR0000 FORN ON FORN.FOR_CODIGO = IDI.FOR_CODIGO ' +
    FILTROS +
    'ORDER BY IDI.IDI_DATA_DOCUMENTO, IDI.IDI_REGISTRO, IBL.IBL_REGISTRO';

  qHistorico.SQL.Text :=
    'SELECT IBH.IBH_DATA_ALTERACAO, ' +
    '       CASE ' +
    '         WHEN IBH.IBH_SITUACAO_ANTERIOR IS NULL THEN ''Inicial'' ' +
    '         WHEN IBL.IBL_NATUREZA = ''D'' THEN ' +
    '           CASE IBH.IBH_SITUACAO_ANTERIOR ' +
    '             WHEN ''P'' THEN ''P - Pendente'' ' +
    '             WHEN ''E'' THEN ''E - Extinto'' ' +
    '             ELSE ''A - Anulado'' END ' +
    '         ELSE CASE IBH.IBH_SITUACAO_ANTERIOR ' +
    '           WHEN ''A'' THEN ''A - A apropriar'' ' +
    '           WHEN ''P'' THEN ''P - Apropriado'' ' +
    '           WHEN ''U'' THEN ''U - Utilizado'' ' +
    '           ELSE ''E - Estornado'' END ' +
    '       END AS IBH_SITUACAO_ANTERIOR, ' +
    '       CASE WHEN IBL.IBL_NATUREZA = ''D'' THEN ' +
    '         CASE IBH.IBH_SITUACAO_NOVA ' +
    '           WHEN ''P'' THEN ''P - Pendente'' ' +
    '           WHEN ''E'' THEN ''E - Extinto'' ' +
    '           ELSE ''A - Anulado'' END ' +
    '       ELSE CASE IBH.IBH_SITUACAO_NOVA ' +
    '         WHEN ''A'' THEN ''A - A apropriar'' ' +
    '         WHEN ''P'' THEN ''P - Apropriado'' ' +
    '         WHEN ''U'' THEN ''U - Utilizado'' ' +
    '         ELSE ''E - Estornado'' END ' +
    '       END AS IBH_SITUACAO_NOVA, ' +
    '       CASE IBH.IBH_ORIGEM WHEN ''D'' THEN ''Documento fiscal'' ' +
    '         WHEN ''U'' THEN ''Usuario'' WHEN ''C'' THEN ''Carga inicial'' ' +
    '         ELSE ''Importacao'' END AS ORIGEM_DESC, ' +
    '       IBH.IBH_JUSTIFICATIVA, IBH.USU_CODIGO ' +
    'FROM IBSCBS_LANCAMENTO_HISTORICO IBH ' +
    'JOIN IBSCBS_LANCAMENTO IBL ' +
    '  ON IBL.IBL_REGISTRO = IBH.IBL_REGISTRO ' +
    'WHERE IBH.IBL_REGISTRO = :IBL_REGISTRO ' +
    'ORDER BY IBH.IBH_DATA_ALTERACAO DESC, IBH.IBH_REGISTRO DESC';
end;

procedure TfrmApuracaoIBSCBS.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  qHistorico.Close;
  qLancamentos.Close;
  qResumo.Close;
  inherited;
  Action := caFree;
  frmApuracaoIBSCBS := nil;
end;

procedure TfrmApuracaoIBSCBS.FormCreate(Sender: TObject);
begin
  inherited;
  ConfigurarCombos;
  ConfigurarConsultas;
  AtualizarMatriz;
  LimparResultados;
end;

procedure TfrmApuracaoIBSCBS.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F5 then
  begin
    btnConsultar.Click;
    Key := 0;
  end
  else if Key = VK_ESCAPE then
  begin
    Close;
    Key := 0;
  end;
end;

procedure TfrmApuracaoIBSCBS.FormResize(Sender: TObject);
var
  Largura: Integer;
begin
  Largura := (sgResumo.ClientWidth - sgResumo.ColCount) div
    sgResumo.ColCount;
  if Largura < 55 then
    Largura := 55;
  sgResumo.DefaultColWidth := Largura;
end;

procedure TfrmApuracaoIBSCBS.FormShow(Sender: TObject);
var
  AnoAtual: string;
begin
  inherited;
  lblEmpresa.Caption := 'Empresa: ' + Trim(DBInicio.Empresa.EMP_CODIGO);
  cbMes.ItemIndex := MonthOf(Date) - 1;
  AnoAtual := IntToStr(YearOf(Date));
  cbAno.ItemIndex := cbAno.Items.IndexOf(AnoAtual);
end;

procedure TfrmApuracaoIBSCBS.LimparResultados;
begin
  qHistorico.Close;
  qLancamentos.Close;
  qResumo.Close;
  AtualizarMatriz;
  lblDebitosValor.Caption := 'R$ 0,00';
  lblCreditosValor.Caption := 'R$ 0,00';
  lblSaldoValor.Caption := 'R$ 0,00';
  lblRegistrosValor.Caption := '0';
  lblLancamentos.Caption := 'Lancamentos';
end;

procedure TfrmApuracaoIBSCBS.qLancamentosAfterScroll(DataSet: TDataSet);
begin
  CarregarHistorico;
end;

end.
