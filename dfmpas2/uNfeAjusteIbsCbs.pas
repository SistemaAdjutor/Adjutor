unit uNfeAjusteIbsCbs;

interface

uses
  Data.SqlExpr;

type
  TNfeAjusteIbsCbs = class
  private
    class function CriarConsulta: TSQLQuery; static;
    class procedure ValidarItensOriginais(const ANfaRegistro,
      AOrigemRegistro: Integer; const AEmpresaCodigo,
      ATipoFonte: string); static;
    class procedure ValidarNotaOriginalVenda(const AOrigemRegistro: Integer;
      const AEmpresaCodigo: string); static;
    class procedure ValidarNotaOriginalEntrada(
      const AOrigemRegistro: Integer; const AEmpresaCodigo: string); static;
    class procedure ValidarAdiantamento(const ANfRegistro: Integer;
      const ACodigoConta, AEmpresaCodigo, AClienteCodigo: string;
      const ADataPagamento: TDateTime; const AValorBase: Currency); static;
  public
    class procedure AntesDeEnviar(const ANfRegistro: Integer); static;
  end;

implementation

uses
  System.SysUtils,
  InicioDB;

class function TNfeAjusteIbsCbs.CriarConsulta: TSQLQuery;
begin
  Result := TSQLQuery.Create(nil);
  Result.SQLConnection := DBInicio.MainDB;
end;

class procedure TNfeAjusteIbsCbs.ValidarItensOriginais(
  const ANfaRegistro, AOrigemRegistro: Integer;
  const AEmpresaCodigo, ATipoFonte: string);
var
  Consulta: TSQLQuery;
  ItensInvalidos: Integer;
  ItensTotal: Integer;
begin
  Consulta := CriarConsulta;
  try
    if ATipoFonte = 'E' then
      Consulta.SQL.Text :=
        'SELECT COUNT(*) AS ITEM_TOTAL, ' +
        '       COALESCE(SUM(CASE WHEN ' +
        '         IDI.EMP_CODIGO = :EMP_CODIGO ' +
        '         AND IDI.IDI_TIPO_FONTE = ''E'' ' +
        '         AND IDI.IDI_ENF_REGISTRO = :ORIGEM_REGISTRO ' +
        '         AND NAI.NAI_NF_ITEM_ORIGINAL_REGISTRO = IDI.IDI_ENFI_REGISTRO ' +
        '         THEN 1 ELSE 0 END), 0) AS ITEM_VALIDO ' +
        'FROM IBSCBS_NFE_AJUSTE_ITEM NAI ' +
        'LEFT JOIN IBSCBS_DOCUMENTO_ITEM IDI ' +
        '  ON IDI.IDI_REGISTRO = NAI.NAI_IDI_ORIGINAL ' +
        'WHERE NAI.NFA_NF_REGISTRO = :NFA_NF_REGISTRO'
    else if ATipoFonte = 'S' then
      Consulta.SQL.Text :=
        'SELECT COUNT(*) AS ITEM_TOTAL, ' +
        '       COALESCE(SUM(CASE WHEN ' +
        '         IDI.EMP_CODIGO = :EMP_CODIGO ' +
        '         AND IDI.IDI_TIPO_FONTE = ''S'' ' +
        '         AND IDI.IDI_NF_REGISTRO = :ORIGEM_REGISTRO ' +
        '         AND NAI.NAI_NF_ITEM_ORIGINAL_REGISTRO = IDI.IDI_NFI_REGISTRO ' +
        '         THEN 1 ELSE 0 END), 0) AS ITEM_VALIDO ' +
        'FROM IBSCBS_NFE_AJUSTE_ITEM NAI ' +
        'LEFT JOIN IBSCBS_DOCUMENTO_ITEM IDI ' +
        '  ON IDI.IDI_REGISTRO = NAI.NAI_IDI_ORIGINAL ' +
        'WHERE NAI.NFA_NF_REGISTRO = :NFA_NF_REGISTRO'
    else
      raise EArgumentException.Create(
        'A origem dos itens do ajuste nao e suportada.');

    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.ParamByName('ORIGEM_REGISTRO').AsInteger := AOrigemRegistro;
    Consulta.ParamByName('NFA_NF_REGISTRO').AsInteger := ANfaRegistro;
    Consulta.Open;

    ItensTotal := Consulta.FieldByName('ITEM_TOTAL').AsInteger;
    ItensInvalidos := ItensTotal -
      Consulta.FieldByName('ITEM_VALIDO').AsInteger;
    if (ItensTotal = 0) or (ItensInvalidos <> 0) then
      raise Exception.Create(
        'Os itens do ajuste nao correspondem ao documento e aos itens originais.');
  finally
    Consulta.Free;
  end;
end;

class procedure TNfeAjusteIbsCbs.ValidarNotaOriginalVenda(
  const AOrigemRegistro: Integer; const AEmpresaCodigo: string);
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT NF_STATUS_NFE, NF_CANCELADA ' +
      'FROM NF0001 ' +
      'WHERE NF_REGISTRO = :NF_REGISTRO ' +
      '  AND EMP_CODIGO = :EMP_CODIGO';
    Consulta.ParamByName('NF_REGISTRO').AsInteger := AOrigemRegistro;
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.Open;

    if Consulta.IsEmpty then
      raise Exception.Create(
        'A NF-e de venda original nao foi localizada nesta empresa.');
    if Consulta.FieldByName('NF_STATUS_NFE').AsString <> 'A' then
      raise Exception.Create(
        'A NF-e de venda original nao esta autorizada.');
    if Consulta.FieldByName('NF_CANCELADA').AsString <> 'N' then
      raise Exception.Create(
        'A NF-e de venda original esta cancelada ou sem situacao valida.');
  finally
    Consulta.Free;
  end;
end;

class procedure TNfeAjusteIbsCbs.ValidarNotaOriginalEntrada(
  const AOrigemRegistro: Integer; const AEmpresaCodigo: string);
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT ENF_REGISTRO ' +
      'FROM ENF0001 ' +
      'WHERE ENF_REGISTRO = :ENF_REGISTRO ' +
      '  AND EMP_CODIGO = :EMP_CODIGO';
    Consulta.ParamByName('ENF_REGISTRO').AsInteger := AOrigemRegistro;
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.Open;

    if Consulta.IsEmpty then
      raise Exception.Create(
        'A NF-e original recebida nao foi localizada nesta empresa.');
  finally
    Consulta.Free;
  end;
end;

class procedure TNfeAjusteIbsCbs.ValidarAdiantamento(
  const ANfRegistro: Integer; const ACodigoConta, AEmpresaCodigo,
  AClienteCodigo: string; const ADataPagamento: TDateTime;
  const AValorBase: Currency);
var
  Consulta: TSQLQuery;
  SaldoFinanceiro: Currency;
  SaldoFiscal: Currency;
  ValorUtilizado: Currency;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT TIPO, CONTA, CANCELAMENTO, COD_CLIENTE, EMP_CODIGO, ' +
      '       DATA_PAGAMENTO, VALOR, VALOR_UTILIZADO ' +
      'FROM CONTA_CORRENTE ' +
      'WHERE CODIGO = :CODIGO';
    Consulta.ParamByName('CODIGO').AsString := ACodigoConta;
    Consulta.Open;

    if Consulta.IsEmpty then
      raise Exception.Create(
        'O credito financeiro associado ao Debito 06 nao foi localizado.');
    if (Consulta.FieldByName('TIPO').AsString <> 'C') or
       (Consulta.FieldByName('CONTA').AsString <> 'C') then
      raise Exception.Create(
        'A origem do Debito 06 nao e um credito de cliente.');
    if Consulta.FieldByName('CANCELAMENTO').AsString <> '0' then
      raise Exception.Create(
        'O credito financeiro esta cancelado ou sem situacao valida.');
    if Consulta.FieldByName('COD_CLIENTE').AsString <> AClienteCodigo then
      raise Exception.Create(
        'O credito financeiro pertence a outro cliente.');
    if Consulta.FieldByName('EMP_CODIGO').AsString <> AEmpresaCodigo then
      raise Exception.Create(
        'O credito financeiro pertence a outra empresa ou nao possui empresa.');
    if Consulta.FieldByName('DATA_PAGAMENTO').IsNull then
      raise Exception.Create(
        'A data efetiva do pagamento nao foi informada no credito financeiro.');
    if Consulta.FieldByName('DATA_PAGAMENTO').AsDateTime <> ADataPagamento then
      raise Exception.Create(
        'A data de pagamento do ajuste diverge da origem financeira.');
    if Consulta.FieldByName('VALOR').IsNull then
      raise Exception.Create(
        'O valor do credito financeiro nao foi informado.');

    ValorUtilizado := 0;
    if not Consulta.FieldByName('VALOR_UTILIZADO').IsNull then
      ValorUtilizado :=
        Consulta.FieldByName('VALOR_UTILIZADO').AsCurrency;
    SaldoFinanceiro :=
      Consulta.FieldByName('VALOR').AsCurrency - ValorUtilizado;

    Consulta.Close;
    Consulta.SQL.Text :=
      'SELECT COALESCE(SUM(NFA_VALOR_BASE), 0) AS VALOR_FISCAL ' +
      'FROM IBSCBS_NFE_AJUSTE ' +
      'WHERE NFA_CODIGO_CONTA_CORRENTE = :CODIGO ' +
      '  AND NFA_NF_REGISTRO <> :NF_REGISTRO ' +
      '  AND NFA_SITUACAO_SALDO IN (''R'', ''C'')';
    Consulta.ParamByName('CODIGO').AsString := ACodigoConta;
    Consulta.ParamByName('NF_REGISTRO').AsInteger := ANfRegistro;
    Consulta.Open;
    SaldoFiscal := Consulta.FieldByName('VALOR_FISCAL').AsCurrency;

    if (AValorBase <= 0) or
       (SaldoFiscal + AValorBase > SaldoFinanceiro) then
      raise Exception.Create(
        'O valor do Debito 06 excede o saldo financeiro disponivel.');
  finally
    Consulta.Free;
  end;
end;

class procedure TNfeAjusteIbsCbs.AntesDeEnviar(
  const ANfRegistro: Integer);
var
  Consulta: TSQLQuery;
  CodigoConta: string;
  ClienteCodigo: string;
  EmpresaCodigo: string;
  Finalidade: Integer;
  NfaRegistro: Integer;
  OrigemRegistro: Integer;
  SituacaoSaldo: string;
  TipoAjuste: string;
  ValorBase: Currency;
  DataPagamento: TDateTime;
begin
  if ANfRegistro <= 0 then
    raise EArgumentOutOfRangeException.Create(
      'O registro da NF-e deve ser maior que zero.');
  if not DBInicio.MainDB.Connected then
    raise Exception.Create(
      'A conexao padrao com o banco de dados nao esta ativa.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrao nao foi identificada.');

  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT NF.NF_FINALIDADE, NF.NF_TIPO_AJUSTE, NF.NF_NAC_REGISTRO, ' +
      '       NF.CLI_CODIGO, NAC.NAC_ATIVA, ITA.ITA_ATIVO_EMISSAO, ' +
      '       NFA.NFA_NF_REGISTRO, NFA.NFA_NF_ORIGINAL_REGISTRO, ' +
      '       NFA.NFA_CODIGO_CONTA_CORRENTE, NFA.NFA_DATA_PAGAMENTO, ' +
      '       NFA.NFA_VALOR_BASE, NFA.NFA_SITUACAO_SALDO ' +
      'FROM NF0001 NF ' +
      'LEFT JOIN IBSCBS_NFE_NATUREZA NAC ' +
      '  ON NAC.NAC_REGISTRO = NF.NF_NAC_REGISTRO ' +
      ' AND NAC.EMP_CODIGO = NF.EMP_CODIGO ' +
      ' AND NAC.NAC_FINALIDADE = NF.NF_FINALIDADE ' +
      ' AND NAC.NAC_TIPO_AJUSTE = NF.NF_TIPO_AJUSTE ' +
      'LEFT JOIN IBSCBS_NFE_TIPO_AJUSTE ITA ' +
      '  ON ITA.ITA_FINALIDADE = NF.NF_FINALIDADE ' +
      ' AND ITA.ITA_TIPO = NF.NF_TIPO_AJUSTE ' +
      'LEFT JOIN IBSCBS_NFE_AJUSTE NFA ' +
      '  ON NFA.NFA_NF_REGISTRO = NF.NF_REGISTRO ' +
      'WHERE NF.NF_REGISTRO = :NF_REGISTRO ' +
      '  AND NF.EMP_CODIGO = :EMP_CODIGO';
    Consulta.ParamByName('NF_REGISTRO').AsInteger := ANfRegistro;
    Consulta.ParamByName('EMP_CODIGO').AsString := EmpresaCodigo;
    Consulta.Open;

    if Consulta.IsEmpty then
      raise Exception.CreateFmt(
        'A NF-e %d nao foi localizada para a empresa padrao.',
        [ANfRegistro]);

    if Consulta.FieldByName('NF_FINALIDADE').IsNull then
      Exit;
    Finalidade := Consulta.FieldByName('NF_FINALIDADE').AsInteger;
    if not (Finalidade in [5, 6]) then
      Exit;

    TipoAjuste := Trim(Consulta.FieldByName('NF_TIPO_AJUSTE').AsString);
    if (Consulta.FieldByName('NF_NAC_REGISTRO').IsNull) or
       (Consulta.FieldByName('NAC_ATIVA').AsString <> 'S') then
      raise Exception.Create(
        'A natureza fiscal do ajuste esta ausente ou inativa.');
    if Consulta.FieldByName('ITA_ATIVO_EMISSAO').AsString <> 'S' then
      raise Exception.Create(
        'O tipo de ajuste nao esta habilitado para emissao.');

    if (Finalidade = 5) and (TipoAjuste <> '03') and
       (TipoAjuste <> '06') then
      raise Exception.Create(
        'A finalidade 5 exige tipo de credito 03 ou 06 neste escopo.');
    if (Finalidade = 6) and (TipoAjuste <> '06') and
       (TipoAjuste <> '09') then
      raise Exception.Create(
        'A finalidade 6 exige tipo de debito 06 ou 09 neste escopo.');

    if Consulta.FieldByName('NFA_NF_REGISTRO').IsNull then
      raise Exception.Create(
        'O controle de origem e saldo do ajuste nao foi gravado.');

    NfaRegistro := Consulta.FieldByName('NFA_NF_REGISTRO').AsInteger;
    SituacaoSaldo :=
      Consulta.FieldByName('NFA_SITUACAO_SALDO').AsString;
    if (SituacaoSaldo <> 'N') and (SituacaoSaldo <> 'L') then
      raise Exception.Create(
        'O ajuste esta reservado, consumido ou em situacao invalida.');

    ClienteCodigo := Consulta.FieldByName('CLI_CODIGO').AsString;

    if (Finalidade = 6) and (TipoAjuste = '06') then
    begin
      if (not Consulta.FieldByName('NFA_NF_ORIGINAL_REGISTRO').IsNull) or
         Consulta.FieldByName('NFA_CODIGO_CONTA_CORRENTE').IsNull or
         Consulta.FieldByName('NFA_DATA_PAGAMENTO').IsNull or
         Consulta.FieldByName('NFA_VALOR_BASE').IsNull then
        raise Exception.Create(
          'O Debito 06 exige origem financeira, data efetiva do pagamento e valor.');

      CodigoConta :=
        Consulta.FieldByName('NFA_CODIGO_CONTA_CORRENTE').AsString;
      DataPagamento :=
        Consulta.FieldByName('NFA_DATA_PAGAMENTO').AsDateTime;
      ValorBase := Consulta.FieldByName('NFA_VALOR_BASE').AsCurrency;
      Consulta.Close;
      ValidarAdiantamento(ANfRegistro, CodigoConta, EmpresaCodigo,
        ClienteCodigo, DataPagamento, ValorBase);
      Exit;
    end;

    if Consulta.FieldByName('NFA_NF_ORIGINAL_REGISTRO').IsNull or
       not Consulta.FieldByName('NFA_CODIGO_CONTA_CORRENTE').IsNull then
      raise Exception.Create(
        'Este tipo de ajuste exige uma NF-e original e nao aceita origem financeira.');

    OrigemRegistro :=
      Consulta.FieldByName('NFA_NF_ORIGINAL_REGISTRO').AsInteger;
    Consulta.Close;

    if Finalidade = 5 then
    begin
      ValidarNotaOriginalVenda(OrigemRegistro, EmpresaCodigo);
      ValidarItensOriginais(NfaRegistro, OrigemRegistro,
        EmpresaCodigo, 'S');
    end
    else
    begin
      ValidarNotaOriginalEntrada(OrigemRegistro, EmpresaCodigo);
      ValidarItensOriginais(NfaRegistro, OrigemRegistro,
        EmpresaCodigo, 'E');
    end;
  finally
    Consulta.Free;
  end;
end;

end.
