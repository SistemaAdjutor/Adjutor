unit uNotaCreditoRecusa;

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
  Vcl.StdCtrls, Vcl.Grids, Vcl.DBGrids, Vcl.ExtCtrls, Data.FmtBcd;

type
  TfrmNotaCreditoRecusa = class(TfrmBaseDBFDAC)
    pnlNota: TPanel;
    lblNota: TLabel;
    lblOrientacao: TLabel;
    grdItens: TDBGrid;
    pnlRodape: TPanel;
    btnFechar: TButton;
    dsItens: TDataSource;
    qItens: TFDQuery;
    memItens: TFDMemTable;
    procedure btnFecharClick(Sender: TObject);
  private
    procedure DefinirQuantidadeRecusada(Sender: TField; const Text: string);
  public
    procedure CarregarNota(const ANfRegistro: Integer;
      const AEmpresaCodigo: string);
  end;

var
  frmNotaCreditoRecusa: TfrmNotaCreditoRecusa;

implementation

{$R *.dfm}

procedure TfrmNotaCreditoRecusa.CarregarNota(const ANfRegistro: Integer;
  const AEmpresaCodigo: string);
var
  Nota: TFDQuery;
  I: Integer;
begin
  memItens.Close;
  qItens.Close;
  lblNota.Caption := '';

  if (ANfRegistro <= 0) or (Trim(AEmpresaCodigo) = '') then
    raise Exception.Create('Selecione uma nota e sua empresa.');

  Nota := TFDQuery.Create(nil);
  try
    Nota.Connection := dbConn;
    Nota.SQL.Text :=
      'SELECT NF_NOTANUMBER, NF_NUM_NFE, NF_EMISSAO, CLI_CODIGO, ' +
      '       NF_STATUS_NFE, NF_CANCELADA, NF_ENTR_SAID ' +
      'FROM NF0001 WHERE NF_REGISTRO = :REGISTRO ' +
      'AND EMP_CODIGO = :EMPRESA';
    Nota.ParamByName('REGISTRO').AsInteger := ANfRegistro;
    Nota.ParamByName('EMPRESA').AsString := AEmpresaCodigo;
    Nota.Open;

    if Nota.IsEmpty then
      raise Exception.Create('A nota selecionada nao foi localizada nesta empresa.');
    if Nota.FieldByName('NF_STATUS_NFE').AsString <> 'A' then
      raise Exception.Create('Selecione uma NF-e de venda autorizada.');
    if Nota.FieldByName('NF_CANCELADA').AsString <> 'N' then
      raise Exception.Create('A nota selecionada esta cancelada ou sem situacao valida.');
    if Nota.FieldByName('NF_ENTR_SAID').AsString <> 'S' then
      raise Exception.Create('Selecione uma nota de saida.');

    qItens.Connection := dbConn;
    qItens.SQL.Text :=
      'SELECT IDI.IDI_NUMERO_ITEM, IT.PRD_REFER, IT.PRD_DESCRI, ' +
      '       IDI.IDI_QUANTIDADE, ' +
      '       CAST(IDI.IDI_QUANTIDADE - COALESCE(USO.QTDE, 0) ' +
      '         AS NUMERIC(18,5)) AS LIMITE_PARCIAL, ' +
      '       COALESCE(USO.QTDE_SEM_VALOR, 0) AS QTDE_SEM_VALOR, ' +
      '       CAST(0 AS NUMERIC(18,5)) AS QTDE_RECUSADA ' +
      'FROM IBSCBS_DOCUMENTO_ITEM IDI ' +
      'JOIN NF_IT01 IT ON IT.NF_REGISTRO = IDI.IDI_NFI_REGISTRO ' +
      ' AND IT.EMP_CODIGO = IDI.EMP_CODIGO ' +
      ' AND IT.NF_IT_NOTANUMER = :NUMERO_INTERNO ' +
      'LEFT JOIN ( ' +
      '  SELECT NAI.NAI_IDI_ORIGINAL, SUM(NAI.NAI_QUANTIDADE_CONSUMIDA) AS QTDE, ' +
      '         SUM(CASE WHEN NAI.NAI_QUANTIDADE_CONSUMIDA IS NULL ' +
      '             THEN 1 ELSE 0 END) AS QTDE_SEM_VALOR ' +
      '  FROM IBSCBS_NFE_AJUSTE_ITEM NAI ' +
      '  JOIN IBSCBS_NFE_AJUSTE NFA ON NFA.NFA_NF_REGISTRO = NAI.NFA_NF_REGISTRO ' +
      '  WHERE NFA.NFA_SITUACAO_SALDO IN (''R'', ''C'') ' +
      '  GROUP BY NAI.NAI_IDI_ORIGINAL ' +
      ') USO ON USO.NAI_IDI_ORIGINAL = IDI.IDI_REGISTRO ' +
      'WHERE IDI.EMP_CODIGO = :EMPRESA ' +
      ' AND IDI.IDI_TIPO_FONTE = ''S'' ' +
      ' AND IDI.IDI_NF_REGISTRO = :REGISTRO ' +
      'ORDER BY IDI.IDI_NUMERO_ITEM';
    qItens.ParamByName('NUMERO_INTERNO').AsString :=
      Nota.FieldByName('NF_NOTANUMBER').AsString;
    qItens.ParamByName('EMPRESA').AsString := AEmpresaCodigo;
    qItens.ParamByName('REGISTRO').AsInteger := ANfRegistro;
    qItens.Open;
    if qItens.IsEmpty then
      raise Exception.Create(
        'A nota nao possui itens de venda com snapshot IBS/CBS localizado.');

    while not qItens.Eof do
    begin
      if qItens.FieldByName('IDI_QUANTIDADE').IsNull then
        raise Exception.CreateFmt(
          'O item %d nao possui quantidade no snapshot IBS/CBS.',
          [qItens.FieldByName('IDI_NUMERO_ITEM').AsInteger]);
      if qItens.FieldByName('QTDE_SEM_VALOR').AsInteger > 0 then
        raise Exception.CreateFmt(
          'O item %d possui reserva ou consumo sem quantidade informada.',
          [qItens.FieldByName('IDI_NUMERO_ITEM').AsInteger]);
      if BcdCompare(qItens.FieldByName('LIMITE_PARCIAL').AsBCD,
        IntegerToBcd(0)) < 0 then
        raise Exception.CreateFmt(
          'As reservas ou consumos do item %d excedem a quantidade original.',
          [qItens.FieldByName('IDI_NUMERO_ITEM').AsInteger]);
      qItens.Next;
    end;

    memItens.CopyDataSet(qItens, [coStructure, coRestart, coAppend]);
    for I := 0 to memItens.FieldCount - 1 do
      memItens.Fields[I].ReadOnly :=
        memItens.Fields[I].FieldName <> 'QTDE_RECUSADA';
    memItens.FieldByName('QTDE_RECUSADA').OnSetText :=
      DefinirQuantidadeRecusada;
    memItens.First;

    lblNota.Caption := Format('Empresa: %s   NF-e: %s   Cliente: %s',
      [AEmpresaCodigo, Nota.FieldByName('NF_NUM_NFE').AsString,
       Nota.FieldByName('CLI_CODIGO').AsString]);
  finally
    Nota.Free;
  end;
end;

procedure TfrmNotaCreditoRecusa.DefinirQuantidadeRecusada(Sender: TField;
  const Text: string);
var
  Quantidade, Normalizada: TBcd;
begin
  if (Trim(Text) = '') or not TryStrToBcd(Trim(Text), Quantidade) then
    raise Exception.Create('Informe uma quantidade numerica valida.');
  if not NormalizeBcd(Quantidade, Normalizada, 18, 5) then
    raise Exception.Create(
      'A quantidade excede a precisao permitida.');
  if BcdCompare(Quantidade, Normalizada) <> 0 then
    raise Exception.Create(
      'A quantidade nao pode ter mais de 5 casas decimais significativas.');
  if BcdCompare(Quantidade, IntegerToBcd(0)) < 0 then
    raise Exception.Create('A quantidade recusada nao pode ser negativa.');
  if BcdCompare(Quantidade,
    memItens.FieldByName('LIMITE_PARCIAL').AsBCD) > 0 then
    raise Exception.Create(
      'A quantidade recusada excede o limite parcial do item.');
  Sender.AsBCD := Normalizada;
end;

procedure TfrmNotaCreditoRecusa.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
