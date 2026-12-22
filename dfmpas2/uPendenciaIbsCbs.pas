unit uPendenciaIbsCbs;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, BaseDBFormFdac, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS,
  FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt,
  FireDAC.Phys.FBDef, FireDAC.UI.Intf, FireDAC.VCLUI.Wait, FireDAC.VCLUI.Error,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Phys, FireDAC.Phys.FB,
  FireDAC.Comp.Client, Data.DB, FireDAC.Comp.UI, FireDAC.Phys.IBBase,
  FireDAC.Comp.DataSet, cxClasses, cxLocalization, ACBrBase, ACBrEnterTab,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids, Vcl.DBGrids, Data.FmtBcd;

type
  TfrmPendenciaIbsCbs = class(TfrmBaseDBFDAC)
    pnlOrientacao: TPanel;
    lblOrientacao: TLabel;
    grdPendencias: TDBGrid;
    pnlRodape: TPanel;
    btnLerEntrada: TButton;
    btnLerArquivo: TButton;
    btnSelecionarEntrada: TButton;
    btnLocalizarVenda: TButton;
    btnSelecionarOriginal: TButton;
    btnAtualizar: TButton;
    btnFechar: TButton;
    pnlReferencias: TPanel;
    lblReferencias: TLabel;
    grdReferencias: TDBGrid;
    pnlVendas: TPanel;
    lblVendas: TLabel;
    grdVendas: TDBGrid;
    pnlSelecao: TPanel;
    lblSelecao: TLabel;
    pnlQuantidade: TPanel;
    lblQuantidade: TLabel;
    edQuantidade: TEdit;
    btnValidarQuantidade: TButton;
    lblValidacao: TLabel;
    dsPendencias: TDataSource;
    qPendencias: TFDQuery;
    dsReferencias: TDataSource;
    memReferencias: TFDMemTable;
    dsVendas: TDataSource;
    qVendas: TFDQuery;
    dlgXml: TOpenDialog;
    procedure AoMostrar(Sender: TObject);
    procedure btnLerEntradaClick(Sender: TObject);
    procedure btnLerArquivoClick(Sender: TObject);
    procedure btnSelecionarEntradaClick(Sender: TObject);
    procedure btnLocalizarVendaClick(Sender: TObject);
    procedure btnSelecionarOriginalClick(Sender: TObject);
    procedure btnValidarQuantidadeClick(Sender: TObject);
    procedure edQuantidadeChange(Sender: TObject);
    procedure btnAtualizarClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure qPendenciasAfterScroll(DataSet: TDataSet);
    procedure memReferenciasAfterScroll(DataSet: TDataSet);
    procedure qVendasAfterScroll(DataSet: TDataSet);
  private
    FItemEntradaSelecionado: Integer;
    FChaveItemSelecionado: string;
    FNumeroOriginalInformado: Integer;
    FChaveVendaPesquisada: string;
    FItemOriginalSelecionado: Integer;
    FNumeroItemOriginal: Integer;
    FRegistroNotaSelecionada: Integer;
    FNumeroNotaSelecionada: string;
    FXmlEntradaConsultado: string;
    procedure AtualizarPendencias;
    procedure LimparReferencias;
    procedure LimparVendas;
    procedure LimparSelecaoOriginal;
    procedure LimparValidacaoQuantidade;
    procedure AtualizarSelecao;
    procedure CalcularLimiteParcial(out AOriginal, AAjustes,
      ADevolucoes, ALimite: TBcd);
    procedure ExibirReferencias(const AXml, AOrigem: string);
  end;

var
  frmPendenciaIbsCbs: TfrmPendenciaIbsCbs;

implementation

uses
  InicioDB, uDebCredIbsCbs;

{$R *.dfm}

procedure TfrmPendenciaIbsCbs.AoMostrar(Sender: TObject);
begin
  inherited FormShow(Sender);
  AtualizarPendencias;
end;

procedure TfrmPendenciaIbsCbs.AtualizarPendencias;
var
  EmpresaCodigo: string;
begin
  if not Assigned(DBInicio) then
    raise Exception.Create('A conexao com o sistema nao foi inicializada.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrao nao foi identificada.');

  LimparReferencias;
  qPendencias.Close;
  qPendencias.Connection := dbConn;
  qPendencias.SQL.Text :=
    'SELECT C.ENF_REGISTRO, E.EMP_CODIGO, E.ENF_NOTANUMBER, ' +
    '       E.FOR_CODIGO, E.ENF_ENTRADA, E.ENF_CANCELADA, ' +
    '       C.IEC_SITUACAO, C.IEC_DETALHE, C.IEC_DATA_INCLUSAO, ' +
    '       CASE WHEN E.ENF_REGISTRO IS NULL THEN ''Entrada nao localizada'' ' +
    '            WHEN E.EMP_CODIGO IS NULL OR TRIM(E.EMP_CODIGO) = '''' ' +
    '              THEN ''Empresa nao identificada'' ' +
    '            ELSE '''' END AS ALERTA ' +
    'FROM IBSCBS_ENTRADA_CONTROLE C ' +
    'LEFT JOIN ENF0001 E ON E.ENF_REGISTRO = C.ENF_REGISTRO ' +
    'WHERE C.IEC_SITUACAO IN (''P'', ''V'', ''E'') ' +
    '  AND (E.EMP_CODIGO = :EMPRESA OR E.EMP_CODIGO IS NULL ' +
    '       OR TRIM(E.EMP_CODIGO) = '''') ' +
    'ORDER BY C.IEC_DATA_INCLUSAO DESC, C.ENF_REGISTRO DESC';
  qPendencias.ParamByName('EMPRESA').AsString := EmpresaCodigo;
  qPendencias.Open;
end;

procedure TfrmPendenciaIbsCbs.LimparReferencias;
begin
  FItemEntradaSelecionado := 0;
  FChaveItemSelecionado := '';
  FNumeroOriginalInformado := 0;
  FXmlEntradaConsultado := '';
  edQuantidade.Clear;
  LimparValidacaoQuantidade;
  LimparVendas;
  memReferencias.Close;
  lblReferencias.Caption :=
    'Referencias do XML (consulta; nenhum vinculo e criado)';
end;

procedure TfrmPendenciaIbsCbs.LimparVendas;
begin
  qVendas.Close;
  FChaveVendaPesquisada := '';
  LimparSelecaoOriginal;
  lblVendas.Caption :=
    'Selecione uma referencia com chave e clique em Localizar venda.';
end;

procedure TfrmPendenciaIbsCbs.LimparSelecaoOriginal;
begin
  FItemOriginalSelecionado := 0;
  FNumeroItemOriginal := 0;
  FRegistroNotaSelecionada := 0;
  FNumeroNotaSelecionada := '';
  LimparValidacaoQuantidade;
  AtualizarSelecao;
end;

procedure TfrmPendenciaIbsCbs.LimparValidacaoQuantidade;
begin
  lblValidacao.Caption :=
    'Validacao parcial; nao verifica pendencias, saldo da entrada ou concorrencia.';
end;

procedure TfrmPendenciaIbsCbs.AtualizarSelecao;
var
  Texto: string;
begin
  Texto := 'Selecao temporaria: ';
  if FItemEntradaSelecionado > 0 then
    Texto := Texto + Format('item devolvido %d', [FItemEntradaSelecionado])
  else
    Texto := Texto + 'nenhum item devolvido selecionado';
  if FItemOriginalSelecionado > 0 then
    Texto := Texto + Format(' | NF-e %s (registro %d), item original %d',
      [FNumeroNotaSelecionada, FRegistroNotaSelecionada, FNumeroItemOriginal]);
  lblSelecao.Caption := Texto + ' | Nao grava vinculo nem valida saldo.';
end;

procedure TfrmPendenciaIbsCbs.ExibirReferencias(const AXml, AOrigem: string);
var
  I: Integer;
  Referencias: TReferenciasDevolucao;
  Tipo: string;
begin
  LimparReferencias;
  Referencias := TDebCredIbsCbs.LerReferenciasDevolucao(AXml);
  memReferencias.FieldDefs.Clear;
  memReferencias.FieldDefs.Add('ITEM_ENTRADA', ftInteger);
  memReferencias.FieldDefs.Add('TIPO_REFERENCIA', ftString, 35);
  memReferencias.FieldDefs.Add('CHAVE_REFERENCIADA', ftString, 44);
  memReferencias.FieldDefs.Add('ITEM_ORIGINAL', ftInteger);
  memReferencias.CreateDataSet;
  for I := 0 to High(Referencias) do
  begin
    case Referencias[I].Tipo of
      'C': Tipo := 'Cabecalho';
      'D': Tipo := 'Referencia do item';
      'N': Tipo := 'Sem referencia por item';
      'O': Tipo := 'Outro tipo no cabecalho';
    else
      raise Exception.Create('Tipo de referencia nao reconhecido.');
    end;
    memReferencias.Append;
    if Referencias[I].NumeroItemEntrada > 0 then
      memReferencias.FieldByName('ITEM_ENTRADA').AsInteger :=
        Referencias[I].NumeroItemEntrada;
    memReferencias.FieldByName('TIPO_REFERENCIA').AsString := Tipo;
    if Referencias[I].ChaveAcesso <> '' then
      memReferencias.FieldByName('CHAVE_REFERENCIADA').AsString :=
        Referencias[I].ChaveAcesso;
    if Referencias[I].NumeroItemOriginal > 0 then
      memReferencias.FieldByName('ITEM_ORIGINAL').AsInteger :=
        Referencias[I].NumeroItemOriginal;
    memReferencias.Post;
  end;
  memReferencias.First;
  FXmlEntradaConsultado := AXml;
  lblReferencias.Caption := AOrigem +
    ' - consulta; nenhum vinculo e criado';
end;

procedure TfrmPendenciaIbsCbs.btnLerEntradaClick(Sender: TObject);
var
  Consulta: TFDQuery;
  EmpresaCodigo: string;
  Registro: Integer;
  XmlEntrada: string;
begin
  LimparReferencias;
  if not qPendencias.Active or qPendencias.IsEmpty then
    raise Exception.Create('Selecione uma entrada pendente.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if (EmpresaCodigo = '') or
     (Trim(qPendencias.FieldByName('EMP_CODIGO').AsString) <> EmpresaCodigo) then
    raise Exception.Create(
      'A entrada nao possui empresa identificada para esta consulta.');
  Registro := qPendencias.FieldByName('ENF_REGISTRO').AsInteger;

  Consulta := TFDQuery.Create(nil);
  try
    Consulta.Connection := dbConn;
    Consulta.SQL.Text :=
      'SELECT ENF_XML FROM ENF0001 ' +
      'WHERE ENF_REGISTRO = :REGISTRO AND EMP_CODIGO = :EMPRESA';
    Consulta.ParamByName('REGISTRO').AsInteger := Registro;
    Consulta.ParamByName('EMPRESA').AsString := EmpresaCodigo;
    Consulta.Open;
    if Consulta.IsEmpty or Consulta.FieldByName('ENF_XML').IsNull then
      raise Exception.Create('O XML da entrada selecionada nao foi localizado.');
    XmlEntrada := Consulta.FieldByName('ENF_XML').AsString;
  finally
    Consulta.Free;
  end;
  ExibirReferencias(XmlEntrada, Format('XML da entrada %d', [Registro]));
end;

procedure TfrmPendenciaIbsCbs.btnLerArquivoClick(Sender: TObject);
var
  Xml: TStringList;
begin
  if not dlgXml.Execute then
    Exit;
  LimparReferencias;
  Xml := TStringList.Create;
  try
    Xml.LoadFromFile(dlgXml.FileName, TEncoding.UTF8);
    ExibirReferencias(Xml.Text, 'Arquivo XML local');
  finally
    Xml.Free;
  end;
end;

procedure TfrmPendenciaIbsCbs.btnSelecionarEntradaClick(Sender: TObject);
begin
  if not memReferencias.Active or memReferencias.IsEmpty then
    raise Exception.Create('Selecione um item da devolucao na grade de referencias.');
  if memReferencias.FieldByName('ITEM_ENTRADA').IsNull then
    raise Exception.Create(
      'Selecione uma linha de item da devolucao, nao uma referencia de cabecalho.');

  FItemEntradaSelecionado :=
    memReferencias.FieldByName('ITEM_ENTRADA').AsInteger;
  FChaveItemSelecionado :=
    Trim(memReferencias.FieldByName('CHAVE_REFERENCIADA').AsString);
  FNumeroOriginalInformado :=
    memReferencias.FieldByName('ITEM_ORIGINAL').AsInteger;
  edQuantidade.Clear;
  LimparSelecaoOriginal;
end;

procedure TfrmPendenciaIbsCbs.btnLocalizarVendaClick(Sender: TObject);
var
  Chave: string;
  EmpresaCodigo: string;
  NumeroItem: Integer;
begin
  LimparVendas;
  if not memReferencias.Active or memReferencias.IsEmpty then
    raise Exception.Create('Selecione uma referencia do XML.');
  Chave := Trim(memReferencias.FieldByName('CHAVE_REFERENCIADA').AsString);
  if Chave = '' then
    raise Exception.Create('A referencia selecionada nao informa uma chave.');
  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrao nao foi identificada.');
  NumeroItem := memReferencias.FieldByName('ITEM_ORIGINAL').AsInteger;

  qVendas.Connection := dbConn;
  qVendas.SQL.Text :=
    'SELECT N.NF_REGISTRO, N.NF_NUM_NFE, N.NF_STATUS_NFE, ' +
    '       N.NF_CANCELADA, N.NF_ENTR_SAID, I.IDI_REGISTRO, ' +
    '       I.IDI_NUMERO_ITEM, I.IDI_QUANTIDADE, ' +
    '       IT.NF_REGISTRO AS ITEM_VENDA_REGISTRO, IT.PRD_REFER, IT.PRD_DESCRI ' +
    'FROM NF0001 N ' +
    'LEFT JOIN IBSCBS_DOCUMENTO_ITEM I ' +
    '  ON I.IDI_NF_REGISTRO = N.NF_REGISTRO ' +
    ' AND I.EMP_CODIGO = N.EMP_CODIGO AND I.IDI_TIPO_FONTE = ''S'' ';
  if NumeroItem > 0 then
    qVendas.SQL.Add(' AND I.IDI_NUMERO_ITEM = :ITEM_ORIGINAL ');
  qVendas.SQL.Add(
    'LEFT JOIN NF_IT01 IT ON IT.NF_REGISTRO = I.IDI_NFI_REGISTRO ' +
    ' AND IT.EMP_CODIGO = N.EMP_CODIGO ' +
    ' AND IT.NF_IT_NOTANUMER = N.NF_NOTANUMBER ' +
    'WHERE N.EMP_CODIGO = :EMPRESA AND N.NF_CHAVE_NFE = :CHAVE ' +
    'ORDER BY N.NF_REGISTRO, I.IDI_NUMERO_ITEM');
  if NumeroItem > 0 then
    qVendas.ParamByName('ITEM_ORIGINAL').AsInteger := NumeroItem;
  qVendas.ParamByName('EMPRESA').AsString := EmpresaCodigo;
  qVendas.ParamByName('CHAVE').AsString := Chave;
  qVendas.Open;
  FChaveVendaPesquisada := Chave;
  if qVendas.IsEmpty then
    lblVendas.Caption := 'Nenhuma nota localizada para esta chave na empresa.'
  else
    lblVendas.Caption := 'Chave consultada: ' + Chave +
      ' | Item vazio: snapshot nao localizado. Quantidade nao e saldo.';
end;

procedure TfrmPendenciaIbsCbs.btnSelecionarOriginalClick(Sender: TObject);
var
  NumeroItem: Integer;
begin
  if FItemEntradaSelecionado <= 0 then
    raise Exception.Create('Selecione primeiro um item da devolucao.');
  if not qVendas.Active or qVendas.IsEmpty then
    raise Exception.Create('Localize e selecione um item original da venda.');
  if qVendas.FieldByName('NF_STATUS_NFE').AsString <> 'A' then
    raise Exception.Create('A NF-e selecionada nao esta autorizada.');
  if qVendas.FieldByName('NF_CANCELADA').AsString <> 'N' then
    raise Exception.Create('A NF-e selecionada esta cancelada ou sem situacao valida.');
  if qVendas.FieldByName('NF_ENTR_SAID').AsString <> 'S' then
    raise Exception.Create('A NF-e selecionada nao e uma nota de saida.');
  if qVendas.FieldByName('IDI_REGISTRO').IsNull or
     qVendas.FieldByName('ITEM_VENDA_REGISTRO').IsNull or
     qVendas.FieldByName('IDI_NUMERO_ITEM').IsNull then
    raise Exception.Create('O item original ou seu snapshot nao foi localizado.');
  if (FChaveItemSelecionado <> '') and
     (FChaveItemSelecionado <> FChaveVendaPesquisada) then
    raise Exception.Create(
      'A venda selecionada diverge da chave informada no item da devolucao.');

  NumeroItem := qVendas.FieldByName('IDI_NUMERO_ITEM').AsInteger;
  if (FNumeroOriginalInformado > 0) and
     (FNumeroOriginalInformado <> NumeroItem) then
    raise Exception.Create(
      'O item selecionado diverge do item original informado no XML.');

  FItemOriginalSelecionado := qVendas.FieldByName('IDI_REGISTRO').AsInteger;
  FNumeroItemOriginal := NumeroItem;
  FRegistroNotaSelecionada := qVendas.FieldByName('NF_REGISTRO').AsInteger;
  FNumeroNotaSelecionada := qVendas.FieldByName('NF_NUM_NFE').AsString;
  LimparValidacaoQuantidade;
  AtualizarSelecao;
end;

procedure TfrmPendenciaIbsCbs.CalcularLimiteParcial(out AOriginal, AAjustes,
  ADevolucoes, ALimite: TBcd);
var
  Consulta: TFDQuery;
begin
  Consulta := TFDQuery.Create(nil);
  try
    Consulta.Connection := dbConn;
    Consulta.SQL.Text :=
      'SELECT X.Q_ORIGINAL, X.Q_AJUSTES, X.Q_DEVOLUCOES, ' +
      '       X.SEM_QTD, X.LINK_INVALIDO, X.NF_STATUS_NFE, ' +
      '       X.NF_CANCELADA, X.NF_ENTR_SAID, ' +
      '       CAST(X.Q_ORIGINAL - X.Q_AJUSTES - X.Q_DEVOLUCOES ' +
      '         AS NUMERIC(18,5)) AS LIMITE_PARCIAL ' +
      'FROM ( ' +
      '  SELECT I.IDI_QUANTIDADE AS Q_ORIGINAL, N.NF_STATUS_NFE, ' +
      '         N.NF_CANCELADA, N.NF_ENTR_SAID, ' +
      '    CAST(COALESCE((SELECT SUM(A.NAI_QUANTIDADE_CONSUMIDA) ' +
      '      FROM IBSCBS_NFE_AJUSTE_ITEM A ' +
      '      JOIN IBSCBS_NFE_AJUSTE F ON F.NFA_NF_REGISTRO = A.NFA_NF_REGISTRO ' +
      '      WHERE A.NAI_IDI_ORIGINAL = I.IDI_REGISTRO ' +
      '        AND F.NFA_SITUACAO_SALDO IN (''R'', ''C'')), 0) ' +
      '      AS NUMERIC(18,5)) AS Q_AJUSTES, ' +
      '    (SELECT COUNT(*) FROM IBSCBS_NFE_AJUSTE_ITEM A ' +
      '      JOIN IBSCBS_NFE_AJUSTE F ON F.NFA_NF_REGISTRO = A.NFA_NF_REGISTRO ' +
      '      WHERE A.NAI_IDI_ORIGINAL = I.IDI_REGISTRO ' +
      '        AND F.NFA_SITUACAO_SALDO IN (''R'', ''C'') ' +
      '        AND (A.NAI_QUANTIDADE_CONSUMIDA IS NULL ' +
      '          OR A.NAI_QUANTIDADE_CONSUMIDA <= 0)) AS SEM_QTD, ' +
      '    CAST(COALESCE((SELECT SUM(V.IEV_QTDE_ORIGINAL) ' +
      '      FROM IBSCBS_ENTRADA_VINCULO V ' +
      '      WHERE V.IDI_ORIGINAL = I.IDI_REGISTRO ' +
      '        AND V.IEV_SITUACAO = ''A''), 0) ' +
      '      AS NUMERIC(18,5)) AS Q_DEVOLUCOES, ' +
      '    (SELECT COUNT(*) FROM IBSCBS_ENTRADA_VINCULO V ' +
      '      LEFT JOIN ENF0001 E ON E.ENF_REGISTRO = V.ENF_REGISTRO ' +
      '      LEFT JOIN ENF_IT01 IT ON IT.ENF_REGISTRO = V.ENFI_REGISTRO ' +
      '      LEFT JOIN IBSCBS_ENTRADA_CONTROLE C ON C.ENF_REGISTRO = V.ENF_REGISTRO ' +
      '      WHERE V.IDI_ORIGINAL = I.IDI_REGISTRO AND V.IEV_SITUACAO = ''A'' ' +
      '        AND (V.IEV_QTDE_ENTRADA IS NULL OR V.IEV_QTDE_ENTRADA <= 0 ' +
      '          OR V.IEV_QTDE_ORIGINAL IS NULL OR V.IEV_QTDE_ORIGINAL <= 0 ' +
      '          OR E.ENF_REGISTRO IS NULL OR E.EMP_CODIGO IS DISTINCT FROM I.EMP_CODIGO ' +
      '          OR E.FOR_CODIGO IS NULL OR TRIM(E.FOR_CODIGO) = '''' ' +
      '          OR E.ENF_NOTANUMBER IS NULL OR TRIM(E.ENF_NOTANUMBER) = '''' ' +
      '          OR E.ENF_CANCELADA IS DISTINCT FROM ''N'' ' +
      '          OR C.IEC_SITUACAO IS DISTINCT FROM ''R'' ' +
      '          OR IT.ENF_REGISTRO IS NULL ' +
      '          OR IT.EMP_CODIGO IS DISTINCT FROM E.EMP_CODIGO ' +
      '          OR IT.FOR_CODIGO IS DISTINCT FROM E.FOR_CODIGO ' +
      '          OR IT.ENF_IT_NOTANUMBER IS DISTINCT FROM E.ENF_NOTANUMBER)) AS LINK_INVALIDO ' +
      '  FROM IBSCBS_DOCUMENTO_ITEM I ' +
      '  JOIN NF0001 N ON N.NF_REGISTRO = I.IDI_NF_REGISTRO ' +
      '    AND N.EMP_CODIGO = I.EMP_CODIGO ' +
      '  WHERE I.IDI_REGISTRO = :ITEM AND I.EMP_CODIGO = :EMPRESA ' +
      '    AND I.IDI_NF_REGISTRO = :NOTA AND I.IDI_TIPO_FONTE = ''S'' ' +
      ') X';
    Consulta.ParamByName('ITEM').AsInteger := FItemOriginalSelecionado;
    Consulta.ParamByName('EMPRESA').AsString := Trim(DBInicio.Empresa.EMP_CODIGO);
    Consulta.ParamByName('NOTA').AsInteger := FRegistroNotaSelecionada;
    Consulta.Open;
    if Consulta.IsEmpty then
      raise Exception.Create('O item original nao foi localizado para a empresa.');
    if (Consulta.FieldByName('NF_STATUS_NFE').AsString <> 'A') or
       (Consulta.FieldByName('NF_CANCELADA').AsString <> 'N') or
       (Consulta.FieldByName('NF_ENTR_SAID').AsString <> 'S') then
      raise Exception.Create('A venda original nao esta autorizada e ativa para saida.');
    if Consulta.FieldByName('Q_ORIGINAL').IsNull then
      raise Exception.Create('O snapshot da venda nao possui quantidade.');
    if Consulta.FieldByName('SEM_QTD').AsInteger > 0 then
      raise Exception.Create('Ha reserva ou consumo sem quantidade valida.');
    if Consulta.FieldByName('LINK_INVALIDO').AsInteger > 0 then
      raise Exception.Create(
        'Ha vinculo ativo de devolucao inconsistente ou ainda nao regularizado.');

    AOriginal := Consulta.FieldByName('Q_ORIGINAL').AsBCD;
    AAjustes := Consulta.FieldByName('Q_AJUSTES').AsBCD;
    ADevolucoes := Consulta.FieldByName('Q_DEVOLUCOES').AsBCD;
    ALimite := Consulta.FieldByName('LIMITE_PARCIAL').AsBCD;
    if BcdCompare(ALimite, IntegerToBcd(0)) < 0 then
      raise Exception.Create(
        'Reservas e devolucoes registradas excedem a quantidade original.');
  finally
    Consulta.Free;
  end;
end;

procedure TfrmPendenciaIbsCbs.btnValidarQuantidadeClick(Sender: TObject);
var
  Ajustes: TBcd;
  Devolucoes: TBcd;
  Entrada: TItemComercialXml;
  Limite: TBcd;
  Normalizada: TBcd;
  Original: TBcd;
  Quantidade: TBcd;
  Venda: TItemComercialXml;
begin
  LimparValidacaoQuantidade;
  if (FItemEntradaSelecionado <= 0) or (FItemOriginalSelecionado <= 0) then
    raise Exception.Create('Selecione os itens devolvido e original.');
  if not qVendas.Active or qVendas.IsEmpty or
     (qVendas.FieldByName('IDI_REGISTRO').AsInteger <> FItemOriginalSelecionado) then
    raise Exception.Create('Selecione novamente o item original.');
  if qVendas.FieldByName('IDI_QUANTIDADE').IsNull then
    raise Exception.Create('O snapshot da venda nao possui quantidade.');

  Entrada := TDebCredIbsCbs.LerItemComercialXml(
    FXmlEntradaConsultado, FItemEntradaSelecionado);
  Venda := TDebCredIbsCbs.LerItemComercialVenda(
    FRegistroNotaSelecionada, Trim(DBInicio.Empresa.EMP_CODIGO),
    FNumeroItemOriginal);
  if Venda.ChaveAcesso <> FChaveVendaPesquisada then
    raise Exception.Create('A chave do XML da venda diverge da nota selecionada.');
  if not SameText(Entrada.Unidade, Venda.Unidade) then
    raise Exception.CreateFmt(
      'Unidades diferentes: devolucao %s, venda %s. Conversao ainda nao suportada.',
      [Entrada.Unidade, Venda.Unidade]);
  if BcdCompare(qVendas.FieldByName('IDI_QUANTIDADE').AsBCD,
    Venda.Quantidade) <> 0 then
    raise Exception.Create(
      'A quantidade do snapshot diverge da quantidade no XML da venda.');

  if (Trim(edQuantidade.Text) = '') or
     not TryStrToBcd(Trim(edQuantidade.Text), Quantidade) then
    raise Exception.Create('Informe uma quantidade numerica valida.');
  if not NormalizeBcd(Quantidade, Normalizada, 18, 5) then
    raise Exception.Create('A quantidade excede a precisao permitida.');
  if BcdCompare(Quantidade, Normalizada) <> 0 then
    raise Exception.Create(
      'A quantidade nao pode ter mais de 5 casas decimais significativas.');
  if BcdCompare(Normalizada, IntegerToBcd(0)) <= 0 then
    raise Exception.Create('A quantidade deve ser maior que zero.');
  if BcdCompare(Normalizada, Entrada.Quantidade) > 0 then
    raise Exception.Create('A quantidade excede o total do item no XML de devolucao.');
  if BcdCompare(Normalizada, Venda.Quantidade) > 0 then
    raise Exception.Create('A quantidade excede o total do item no XML da venda.');

  CalcularLimiteParcial(Original, Ajustes, Devolucoes, Limite);
  if BcdCompare(Original, Venda.Quantidade) <> 0 then
    raise Exception.Create(
      'A quantidade atual do snapshot diverge do XML da venda.');
  if BcdCompare(Normalizada, Limite) > 0 then
    raise Exception.Create(
      'A quantidade adicional excede o limite parcial apos reservas e devolucoes registradas.');

  lblValidacao.Caption := Format(
    'Limite parcial antes da qtd.: %s; reservas/consumos: %s; devolucoes: %s. Nao verifica pendencias, entrada ou concorrencia.',
    [BcdToStr(Limite), BcdToStr(Ajustes), BcdToStr(Devolucoes)]);
end;

procedure TfrmPendenciaIbsCbs.edQuantidadeChange(Sender: TObject);
begin
  if Assigned(lblValidacao) and not (csDestroying in ComponentState) then
    LimparValidacaoQuantidade;
end;

procedure TfrmPendenciaIbsCbs.qPendenciasAfterScroll(DataSet: TDataSet);
begin
  if not (csDestroying in ComponentState) then
    LimparReferencias;
end;

procedure TfrmPendenciaIbsCbs.memReferenciasAfterScroll(DataSet: TDataSet);
begin
  if not (csDestroying in ComponentState) then
    LimparVendas;
end;

procedure TfrmPendenciaIbsCbs.qVendasAfterScroll(DataSet: TDataSet);
begin
  if not (csDestroying in ComponentState) then
    LimparSelecaoOriginal;
end;

procedure TfrmPendenciaIbsCbs.btnAtualizarClick(Sender: TObject);
begin
  AtualizarPendencias;
end;

procedure TfrmPendenciaIbsCbs.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
