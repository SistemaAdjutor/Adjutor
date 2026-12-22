unit uDebCredIbsCbs;

interface

uses
  Data.SqlExpr, Data.FmtBcd;

type
  TItemComercialXml = record
    ChaveAcesso: string;
    Unidade: string;
    Quantidade: TBcd;
  end;

  TReferenciaDevolucao = record
    NumeroItemEntrada: Integer;
    Tipo: Char;
    ChaveAcesso: string;
    NumeroItemOriginal: Integer;
  end;

  TReferenciasDevolucao = array of TReferenciaDevolucao;

  TDebCredIbsCbs = class
  private type
    TValorXml = record
      Informado: Boolean;
      Valor: Double;
    end;

    TLancamentoXml = record
      Tributo: string;
      Aliquota: TValorXml;
      PercentualDiferimento: TValorXml;
      ValorDiferimento: TValorXml;
      ValorDevolvido: TValorXml;
      PercentualReducao: TValorXml;
      AliquotaEfetiva: TValorXml;
      ValorTributo: Double;
    end;

    TLancamentosXml = array of TLancamentoXml;

    TItemXml = record
      Numero: Integer;
      Cst: string;
      ClasseTributaria: string;
      BaseCalculo: TValorXml;
      Lancamentos: TLancamentosXml;
    end;

    TItensXml = array of TItemXml;

    TDadosNota = record
      ChaveAcesso: string;
      ClienteCodigo: string;
      DataEmissao: TDateTime;
      Finalidade: Integer;
      Integrada: Boolean;
      Numero: string;
    end;

    TDadosItemNota = record
      Registro: Integer;
      Quantidade: TValorXml;
    end;

    TDadosEntrada = record
      ChaveAcesso: string;
      DataEmissao: TDateTime;
      DataEscrituracao: TDateTime;
      FornecedorCodigo: string;
      Numero: string;
    end;

    TDadosItemEntrada = record
      Registro: Integer;
      Quantidade: TValorXml;
    end;

    class function CriarConsulta: TSQLQuery; static;
    class procedure BloquearEntrada(const AEnfRegistro: Integer;
      const AEmpresaCodigo: string); static;
    class function CarregarDadosNota(const ANfRegistro: Integer;
      const AEmpresaCodigo: string): TDadosNota; static;
    class function CarregarDadosEntrada(const AEnfRegistro: Integer;
      const AEmpresaCodigo: string): TDadosEntrada; static;
    class function CarregarItemNota(const ADadosNota: TDadosNota;
      const AEmpresaCodigo: string;
      const ANumeroItem: Integer): TDadosItemNota; static;
    class function CarregarItemEntrada(const ADadosEntrada: TDadosEntrada;
      const AEmpresaCodigo: string;
      const ANumeroItem: Integer): TDadosItemEntrada; static;
    class function CarregarXmlAutorizado(const ANfRegistro: Integer;
      const AEmpresaCodigo: string): string; static;
    class function CarregarXmlEntrada(const AEnfRegistro: Integer;
      const AEmpresaCodigo: string): string; static;
    class function InterpretarXml(const AXml: string;
      out AFinalidade: Integer; out ACompetencia,
      AChaveAcesso: string): TItensXml; static;
    class procedure BloquearNota(const ANfRegistro: Integer;
      const AEmpresaCodigo: string); static;
    class procedure ObterQuantidadesPersistidas(const ANfRegistro: Integer;
      const AEmpresaCodigo: string; out AItens, ALancamentos,
      AHistoricos: Integer); static;
    class procedure ObterQuantidadesPersistidasEntrada(
      const AEnfRegistro: Integer; const AEmpresaCodigo: string;
      out AItens, ALancamentos, AHistoricos: Integer); static;
    class procedure PersistirItens(const AItens: TItensXml;
      const ADadosNota: TDadosNota; const AEmpresaCodigo: string;
      const ACompetencia: string; const ANfRegistro,
      AUsuarioCodigo: Integer); static;
    class procedure PersistirItensEntrada(const AItens: TItensXml;
      const ADadosEntrada: TDadosEntrada; const AEmpresaCodigo: string;
      const ACompetencia: string; const AEnfRegistro,
      AUsuarioCodigo: Integer); static;
    class function ProximoRegistro(const ASequence: string): Integer; static;
  public
    class procedure NotaDeSaida(const ANfRegistro: Integer);
    class procedure NotaDeEntrada(const AEnfRegistro: Integer);
    class procedure VerificarEntradaPendente(const AEnfRegistro: Integer);
    class function LerReferenciasDevolucao(
      const AXml: string): TReferenciasDevolucao;
    class function LerItemComercialXml(const AXml: string;
      const ANumeroItem: Integer): TItemComercialXml;
    class function LerItemComercialVenda(const ANfRegistro: Integer;
      const AEmpresaCodigo: string;
      const ANumeroItem: Integer): TItemComercialXml;
    class procedure CancelarNotaDeSaida(const ANfRegistro: Integer;
      const AJustificativa: string);
    class procedure CancelarNotaDeEntrada(const AEnfRegistro: Integer);
    class procedure CancelarItemNotaDeEntrada(
      const AEnfiRegistro: Integer);
    class procedure ApropriarCreditos(
      const ALancamentos: array of Integer);
  end;

implementation

uses
  System.SysUtils,
  Xml.XMLDoc,
  Xml.XMLIntf,
  Data.DB,
  Winapi.Windows,
  InicioDB;

type
  TXmlNodeArray = array of IXMLNode;

class procedure TDebCredIbsCbs.ApropriarCreditos(
  const ALancamentos: array of Integer);
var
  Comando: TSQLQuery;
  Consulta: TSQLQuery;
  EmpresaCodigo: string;
  I: Integer;
  Transacao: TTransactionDesc;
  TransacaoPropria: Boolean;
  UsuarioCodigo: Integer;
begin
  if Length(ALancamentos) = 0 then
    raise EArgumentException.Create(
      'Informe ao menos um lançamento para apropriação.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrão não foi identificada.');

  if not TryStrToInt(Trim(DBInicio.Usuario.CODIGO), UsuarioCodigo) or
     (UsuarioCodigo < 0) then
    raise Exception.Create('O usuário logado não foi identificado.');

  if not DBInicio.MainDB.Connected then
    raise Exception.Create(
      'A conexão padrão com o banco de dados não está ativa.');

  for I := Low(ALancamentos) to High(ALancamentos) do
    if ALancamentos[I] <= 0 then
      raise EArgumentOutOfRangeException.CreateFmt(
        'O registro do lançamento na posição %d deve ser maior que zero.',
        [I + 1]);

  TransacaoPropria := not DBInicio.MainDB.InTransaction;
  if TransacaoPropria then
  begin
    Transacao.TransactionID := Integer(GetTickCount and $7FFFFFFF);
    if Transacao.TransactionID = 0 then
      Transacao.TransactionID := 1;
    Transacao.IsolationLevel := xilREADCOMMITTED;
    DBInicio.MainDB.StartTransaction(Transacao);
  end;

  Consulta := nil;
  Comando := nil;
  try
    try
      Consulta := CriarConsulta;
      Consulta.SQL.Text :=
        'SELECT IBL.IBL_NATUREZA, IBL.IBL_SITUACAO ' +
        'FROM IBSCBS_LANCAMENTO IBL ' +
        'JOIN IBSCBS_DOCUMENTO_ITEM IDI ' +
        '  ON IDI.IDI_REGISTRO = IBL.IDI_REGISTRO ' +
        'WHERE IBL.IBL_REGISTRO = :IBL_REGISTRO ' +
        '  AND IDI.EMP_CODIGO = :EMP_CODIGO';

      for I := Low(ALancamentos) to High(ALancamentos) do
      begin
        Consulta.Close;
        Consulta.ParamByName('IBL_REGISTRO').AsInteger := ALancamentos[I];
        Consulta.ParamByName('EMP_CODIGO').AsString := EmpresaCodigo;
        Consulta.Open;

        if Consulta.IsEmpty then
          raise Exception.CreateFmt(
            'O lançamento de IBS/CBS %d não foi localizado para a empresa atual.',
            [ALancamentos[I]]);

        if Consulta.FieldByName('IBL_NATUREZA').AsString <> 'C' then
          raise Exception.CreateFmt(
            'O lançamento de IBS/CBS %d não é um crédito.',
            [ALancamentos[I]]);

        if Consulta.FieldByName('IBL_SITUACAO').AsString <> 'A' then
          raise Exception.CreateFmt(
            'O crédito de IBS/CBS %d não está na situação A apropriar.',
            [ALancamentos[I]]);
      end;

      Comando := CriarConsulta;
      for I := Low(ALancamentos) to High(ALancamentos) do
      begin
        Comando.SQL.Text :=
          'UPDATE IBSCBS_LANCAMENTO ' +
          'SET IBL_SITUACAO = ''P'' ' +
          'WHERE IBL_REGISTRO = :IBL_REGISTRO ' +
          '  AND IBL_NATUREZA = ''C'' ' +
          '  AND IBL_SITUACAO = ''A''';
        Comando.ParamByName('IBL_REGISTRO').AsInteger := ALancamentos[I];
        Comando.ExecSQL;
        if Comando.RowsAffected <> 1 then
          raise Exception.CreateFmt(
            'O crédito de IBS/CBS %d não pôde ser apropriado.',
            [ALancamentos[I]]);

        Comando.SQL.Text :=
          'INSERT INTO IBSCBS_LANCAMENTO_HISTORICO (' +
          '  IBH_REGISTRO, IBL_REGISTRO, IBH_SITUACAO_ANTERIOR, ' +
          '  IBH_SITUACAO_NOVA, IBH_ORIGEM, IBH_JUSTIFICATIVA, ' +
          '  USU_CODIGO) ' +
          'VALUES (' +
          '  :IBH_REGISTRO, :IBL_REGISTRO, ''A'', ' +
          '  ''P'', ''U'', :IBH_JUSTIFICATIVA, :USU_CODIGO)';
        Comando.ParamByName('IBH_REGISTRO').AsInteger :=
          ProximoRegistro('GEN_IBSCBS_IBH');
        Comando.ParamByName('IBL_REGISTRO').AsInteger := ALancamentos[I];
        Comando.ParamByName('IBH_JUSTIFICATIVA').AsString :=
          'Apropriação manual do crédito na apuração do IBS/CBS.';
        Comando.ParamByName('USU_CODIGO').AsInteger := UsuarioCodigo;
        Comando.ExecSQL;
      end;

      if TransacaoPropria then
        DBInicio.MainDB.Commit(Transacao);
    except
      if TransacaoPropria and DBInicio.MainDB.InTransaction then
        DBInicio.MainDB.Rollback(Transacao);
      raise;
    end;
  finally
    Comando.Free;
    Consulta.Free;
  end;
end;

function NomeNo(const ANo: IXMLNode): string;
var
  Posicao: Integer;
begin
  Result := ANo.NodeName;
  Posicao := LastDelimiter(':', Result);
  if Posicao > 0 then
    Delete(Result, 1, Posicao);
end;

function Filho(const ANo: IXMLNode; const ANome: string): IXMLNode;
var
  I: Integer;
begin
  Result := nil;
  if not Assigned(ANo) then
    Exit;

  for I := 0 to ANo.ChildNodes.Count - 1 do
    if SameText(NomeNo(ANo.ChildNodes[I]), ANome) then
      Exit(ANo.ChildNodes[I]);
end;

function Descendente(const ANo: IXMLNode; const ANome: string): IXMLNode;
var
  I: Integer;
begin
  Result := nil;
  if not Assigned(ANo) then
    Exit;

  if SameText(NomeNo(ANo), ANome) then
    Exit(ANo);

  for I := 0 to ANo.ChildNodes.Count - 1 do
  begin
    Result := Descendente(ANo.ChildNodes[I], ANome);
    if Assigned(Result) then
      Exit;
  end;
end;

procedure ColetarNos(const ANo: IXMLNode; const ANome: string;
  var ANos: TXmlNodeArray);
var
  I: Integer;
begin
  if not Assigned(ANo) then
    Exit;

  if SameText(NomeNo(ANo), ANome) then
  begin
    SetLength(ANos, Length(ANos) + 1);
    ANos[High(ANos)] := ANo;
    Exit;
  end;

  for I := 0 to ANo.ChildNodes.Count - 1 do
    ColetarNos(ANo.ChildNodes[I], ANome, ANos);
end;

function TextoFilho(const ANo: IXMLNode; const ANome: string;
  const AObrigatorio: Boolean): string;
var
  NoFilho: IXMLNode;
begin
  NoFilho := Filho(ANo, ANome);
  if not Assigned(NoFilho) then
  begin
    if AObrigatorio then
      raise Exception.CreateFmt(
        'O campo %s não foi localizado no XML autorizado.', [ANome]);
    Exit('');
  end;

  Result := Trim(NoFilho.Text);
  if AObrigatorio and (Result = '') then
    raise Exception.CreateFmt(
      'O campo %s está vazio no XML autorizado.', [ANome]);
end;

function LerDecimal(const ANo: IXMLNode; const ANome: string;
  const AObrigatorio: Boolean): TDebCredIbsCbs.TValorXml;
var
  Formato: TFormatSettings;
  Texto: string;
begin
  Result.Informado := False;
  Result.Valor := 0;
  Texto := TextoFilho(ANo, ANome, AObrigatorio);
  if Texto = '' then
    Exit;

  Formato := TFormatSettings.Create;
  Formato.DecimalSeparator := '.';
  Formato.ThousandSeparator := #0;
  if not TryStrToFloat(Texto, Result.Valor, Formato) then
    raise Exception.CreateFmt(
      'O valor "%s" do campo %s é inválido no XML autorizado.',
      [Texto, ANome]);
  Result.Informado := True;
end;

function NumeroItem(const ADet: IXMLNode): Integer;
var
  Atributo: IXMLNode;
begin
  Atributo := ADet.AttributeNodes.FindNode('nItem');
  if not Assigned(Atributo) then
    raise Exception.Create(
      'O atributo nItem não foi localizado em um item do XML autorizado.');

  Result := StrToIntDef(Trim(Atributo.Text), 0);
  if Result <= 0 then
    raise Exception.CreateFmt(
      'O atributo nItem "%s" é inválido no XML autorizado.',
      [Atributo.Text]);
end;

function ChaveReferenciada(const ANo: IXMLNode;
  const ANome: string): string;
var
  I: Integer;
begin
  Result := TextoFilho(ANo, ANome, True);
  if Length(Result) <> 44 then
    raise Exception.Create(
      'A chave referenciada deve conter 44 algarismos.');
  for I := 1 to Length(Result) do
    if not (Result[I] in ['0'..'9']) then
      raise Exception.Create(
        'A chave referenciada deve conter apenas algarismos.');
end;

procedure AdicionarReferenciaDevolucao(
  var AReferencias: TReferenciasDevolucao;
  const AReferencia: TReferenciaDevolucao);
begin
  SetLength(AReferencias, Length(AReferencias) + 1);
  AReferencias[High(AReferencias)] := AReferencia;
end;

class function TDebCredIbsCbs.LerReferenciasDevolucao(
  const AXml: string): TReferenciasDevolucao;
var
  Det: IXMLNode;
  Documento: IXMLDocument;
  Ide: IXMLNode;
  InfNFe: IXMLNode;
  I: Integer;
  J: Integer;
  NumeroOriginal: string;
  PossuiReferencia: Boolean;
  Referencia: TReferenciaDevolucao;
  RefNode: IXMLNode;
  TotalItens: Integer;
begin
  SetLength(Result, 0);
  Documento := TXMLDocument.Create(nil);
  Documento.LoadFromXML(AXml);
  Documento.Active := True;
  InfNFe := Descendente(Documento.DocumentElement, 'infNFe');
  if not Assigned(InfNFe) then
    raise Exception.Create('O grupo infNFe nao foi localizado no XML.');
  Ide := Filho(InfNFe, 'ide');
  if not Assigned(Ide) or (TextoFilho(Ide, 'finNFe', True) <> '4') then
    raise Exception.Create('O XML nao identifica uma NF-e de devolucao.');

  for I := 0 to Ide.ChildNodes.Count - 1 do
    if SameText(NomeNo(Ide.ChildNodes[I]), 'NFref') then
    begin
      RefNode := Ide.ChildNodes[I];
      Referencia := Default(TReferenciaDevolucao);
      if Assigned(Filho(RefNode, 'refNFe')) then
      begin
        Referencia.Tipo := 'C';
        Referencia.ChaveAcesso := ChaveReferenciada(RefNode, 'refNFe');
      end
      else
        Referencia.Tipo := 'O';
      AdicionarReferenciaDevolucao(Result, Referencia);
    end;

  TotalItens := 0;
  for I := 0 to InfNFe.ChildNodes.Count - 1 do
  begin
    Det := InfNFe.ChildNodes[I];
    if not SameText(NomeNo(Det), 'det') then
      Continue;
    Inc(TotalItens);
    Referencia := Default(TReferenciaDevolucao);
    Referencia.NumeroItemEntrada := NumeroItem(Det);
    PossuiReferencia := False;
    for J := 0 to Det.ChildNodes.Count - 1 do
    begin
      RefNode := Det.ChildNodes[J];
      if not SameText(NomeNo(RefNode), 'DFeReferenciado') then
        Continue;
      PossuiReferencia := True;
      Referencia.Tipo := 'D';
      Referencia.ChaveAcesso := ChaveReferenciada(RefNode, 'chaveAcesso');
      Referencia.NumeroItemOriginal := 0;
      if Assigned(Filho(RefNode, 'nItem')) then
      begin
        NumeroOriginal := TextoFilho(RefNode, 'nItem', True);
        if not TryStrToInt(NumeroOriginal, Referencia.NumeroItemOriginal) or
           (Referencia.NumeroItemOriginal <= 0) then
          raise Exception.CreateFmt(
            'O item original referenciado pelo item %d e invalido.',
            [Referencia.NumeroItemEntrada]);
      end;
      AdicionarReferenciaDevolucao(Result, Referencia);
    end;
    if not PossuiReferencia then
    begin
      Referencia.Tipo := 'N';
      AdicionarReferenciaDevolucao(Result, Referencia);
    end;
  end;
  if TotalItens = 0 then
    raise Exception.Create('O XML de devolucao nao possui itens.');
end;

class function TDebCredIbsCbs.LerItemComercialXml(const AXml: string;
  const ANumeroItem: Integer): TItemComercialXml;
var
  AtributoId: IXMLNode;
  Det: IXMLNode;
  Documento: IXMLDocument;
  I: Integer;
  InfNFe: IXMLNode;
  ItemEncontrado: Boolean;
  J: Integer;
  Ponto: Boolean;
  Produto: IXMLNode;
  Quantidade: TBcd;
  Texto: string;
begin
  if ANumeroItem <= 0 then
    raise Exception.Create('O numero do item deve ser maior que zero.');
  Result := Default(TItemComercialXml);
  Documento := TXMLDocument.Create(nil);
  Documento.LoadFromXML(AXml);
  Documento.Active := True;
  InfNFe := Descendente(Documento.DocumentElement, 'infNFe');
  if not Assigned(InfNFe) then
    raise Exception.Create('O grupo infNFe nao foi localizado no XML.');

  AtributoId := InfNFe.AttributeNodes.FindNode('Id');
  if Assigned(AtributoId) then
  begin
    Result.ChaveAcesso := Trim(AtributoId.Text);
    if SameText(Copy(Result.ChaveAcesso, 1, 3), 'NFe') then
      Delete(Result.ChaveAcesso, 1, 3);
  end;

  ItemEncontrado := False;
  for I := 0 to InfNFe.ChildNodes.Count - 1 do
  begin
    Det := InfNFe.ChildNodes[I];
    if not SameText(NomeNo(Det), 'det') then
      Continue;
    if NumeroItem(Det) <> ANumeroItem then
      Continue;
    if ItemEncontrado then
      raise Exception.CreateFmt(
        'O XML possui mais de um item com numero %d.', [ANumeroItem]);
    ItemEncontrado := True;
    Produto := Filho(Det, 'prod');
    Result.Unidade := UpperCase(TextoFilho(Produto, 'uCom', True));
    Texto := TextoFilho(Produto, 'qCom', True);
    Ponto := False;
    for J := 1 to Length(Texto) do
    begin
      if Texto[J] = '.' then
      begin
        if Ponto or (J = 1) or (J = Length(Texto)) then
          raise Exception.Create('A quantidade comercial no XML e invalida.');
        Ponto := True;
      end
      else if not (Texto[J] in ['0'..'9']) then
        raise Exception.Create('A quantidade comercial no XML e invalida.');
    end;
    Texto := StringReplace(Texto, '.', FormatSettings.DecimalSeparator, []);
    if not TryStrToBcd(Texto, Quantidade) then
      raise Exception.Create('A quantidade comercial no XML e invalida.');
    if not NormalizeBcd(Quantidade, Result.Quantidade, 18, 5) then
      raise Exception.Create('A quantidade comercial do XML excede a precisao permitida.');
    if (BcdCompare(Quantidade, Result.Quantidade) <> 0) or
       (BcdCompare(Result.Quantidade, IntegerToBcd(0)) <= 0) then
      raise Exception.Create('A quantidade comercial do XML deve ser positiva e ter ate 5 casas decimais.');
  end;
  if not ItemEncontrado then
    raise Exception.CreateFmt('O item %d nao foi localizado no XML.',
      [ANumeroItem]);
end;

class function TDebCredIbsCbs.LerItemComercialVenda(
  const ANfRegistro: Integer; const AEmpresaCodigo: string;
  const ANumeroItem: Integer): TItemComercialXml;
begin
  if (ANfRegistro <= 0) or (Trim(AEmpresaCodigo) = '') then
    raise Exception.Create('Informe a venda e sua empresa.');
  Result := LerItemComercialXml(
    CarregarXmlAutorizado(ANfRegistro, AEmpresaCodigo), ANumeroItem);
end;

procedure ValidarFilhos(const ANo: IXMLNode;
  const APermitidos: array of string; const AContexto: string);
var
  I: Integer;
  J: Integer;
  Permitido: Boolean;
  Nome: string;
begin
  for I := 0 to ANo.ChildNodes.Count - 1 do
  begin
    Nome := NomeNo(ANo.ChildNodes[I]);
    Permitido := False;
    for J := Low(APermitidos) to High(APermitidos) do
      if SameText(Nome, APermitidos[J]) then
      begin
        Permitido := True;
        Break;
      end;

    if not Permitido then
      raise Exception.CreateFmt(
        'O grupo ou campo %s de %s ainda não é suportado pelo controle de IBS/CBS.',
        [Nome, AContexto]);
  end;
end;

procedure AdicionarLancamento(var AItem: TDebCredIbsCbs.TItemXml;
  const AGrupo: IXMLNode; const ATributo: string;
  const ACampoAliquota, ACampoValor: string);
var
  Lancamento: TDebCredIbsCbs.TLancamentoXml;
  GrupoAuxiliar: IXMLNode;
begin
  if not Assigned(AGrupo) then
    Exit;

  Lancamento := Default(TDebCredIbsCbs.TLancamentoXml);

  ValidarFilhos(AGrupo,
    [ACampoAliquota, ACampoValor, 'gDif', 'gDevTrib', 'gRed'],
    NomeNo(AGrupo));

  Lancamento.Tributo := ATributo;
  Lancamento.Aliquota := LerDecimal(AGrupo, ACampoAliquota, True);
  Lancamento.ValorTributo :=
    LerDecimal(AGrupo, ACampoValor, True).Valor;

  GrupoAuxiliar := Filho(AGrupo, 'gDif');
  if Assigned(GrupoAuxiliar) then
  begin
    ValidarFilhos(GrupoAuxiliar, ['pDif', 'vDif'], 'gDif');
    Lancamento.PercentualDiferimento :=
      LerDecimal(GrupoAuxiliar, 'pDif', True);
    Lancamento.ValorDiferimento :=
      LerDecimal(GrupoAuxiliar, 'vDif', True);
  end;

  GrupoAuxiliar := Filho(AGrupo, 'gDevTrib');
  if Assigned(GrupoAuxiliar) then
  begin
    ValidarFilhos(GrupoAuxiliar, ['vDevTrib'], 'gDevTrib');
    Lancamento.ValorDevolvido :=
      LerDecimal(GrupoAuxiliar, 'vDevTrib', True);
  end;

  GrupoAuxiliar := Filho(AGrupo, 'gRed');
  if Assigned(GrupoAuxiliar) then
  begin
    ValidarFilhos(GrupoAuxiliar, ['pRedAliq', 'pAliqEfet'], 'gRed');
    Lancamento.PercentualReducao :=
      LerDecimal(GrupoAuxiliar, 'pRedAliq', True);
    Lancamento.AliquotaEfetiva :=
      LerDecimal(GrupoAuxiliar, 'pAliqEfet', True);
  end;

  SetLength(AItem.Lancamentos, Length(AItem.Lancamentos) + 1);
  AItem.Lancamentos[High(AItem.Lancamentos)] := Lancamento;
end;

procedure AtribuirValorOpcional(const AParametro: TParam;
  const AValor: TDebCredIbsCbs.TValorXml);
begin
  if AValor.Informado then
    AParametro.AsFloat := AValor.Valor
  else
  begin
    AParametro.DataType := ftFloat;
    AParametro.Clear;
  end;
end;

class procedure TDebCredIbsCbs.BloquearNota(const ANfRegistro: Integer;
  const AEmpresaCodigo: string);
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT NF_REGISTRO ' +
      'FROM NF0001 ' +
      'WHERE NF_REGISTRO = :NF_REGISTRO ' +
      '  AND EMP_CODIGO = :EMP_CODIGO ' +
      'WITH LOCK';
    Consulta.ParamByName('NF_REGISTRO').AsInteger := ANfRegistro;
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.Open;
    if Consulta.IsEmpty then
      raise Exception.CreateFmt(
        'A nota fiscal %d não foi localizada para bloqueio.',
        [ANfRegistro]);
  finally
    Consulta.Free;
  end;
end;

class procedure TDebCredIbsCbs.BloquearEntrada(
  const AEnfRegistro: Integer; const AEmpresaCodigo: string);
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT ENF_REGISTRO ' +
      'FROM ENF0001 ' +
      'WHERE ENF_REGISTRO = :ENF_REGISTRO ' +
      '  AND EMP_CODIGO = :EMP_CODIGO ' +
      'WITH LOCK';
    Consulta.ParamByName('ENF_REGISTRO').AsInteger := AEnfRegistro;
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.Open;
    if Consulta.IsEmpty then
      raise Exception.CreateFmt(
        'A nota fiscal de entrada %d não foi localizada para bloqueio.',
        [AEnfRegistro]);
  finally
    Consulta.Free;
  end;
end;

class function TDebCredIbsCbs.CarregarDadosEntrada(
  const AEnfRegistro: Integer;
  const AEmpresaCodigo: string): TDadosEntrada;
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT ENF_CHAVE_NFE, ENF_NOTANUMBER, FOR_CODIGO, ' +
      '       ENF_EMISSAO, ENF_ENTRADA ' +
      'FROM ENF0001 ' +
      'WHERE ENF_REGISTRO = :ENF_REGISTRO ' +
      '  AND EMP_CODIGO = :EMP_CODIGO';
    Consulta.ParamByName('ENF_REGISTRO').AsInteger := AEnfRegistro;
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.Open;

    if Consulta.IsEmpty then
      raise Exception.CreateFmt(
        'A nota fiscal de entrada %d não foi localizada para a empresa %s.',
        [AEnfRegistro, AEmpresaCodigo]);

    Result.ChaveAcesso :=
      Trim(Consulta.FieldByName('ENF_CHAVE_NFE').AsString);
    if Length(Result.ChaveAcesso) <> 44 then
      raise Exception.CreateFmt(
        'A chave de acesso da nota fiscal de entrada %d é inválida.',
        [AEnfRegistro]);

    Result.Numero := Consulta.FieldByName('ENF_NOTANUMBER').AsString;
    Result.FornecedorCodigo :=
      Consulta.FieldByName('FOR_CODIGO').AsString;
    if Trim(Result.FornecedorCodigo) = '' then
      raise Exception.CreateFmt(
        'O fornecedor da nota fiscal de entrada %d não foi informado.',
        [AEnfRegistro]);

    if Consulta.FieldByName('ENF_EMISSAO').IsNull then
      raise Exception.CreateFmt(
        'A data de emissão da nota fiscal de entrada %d não foi informada.',
        [AEnfRegistro]);
    Result.DataEmissao :=
      Consulta.FieldByName('ENF_EMISSAO').AsDateTime;

    if Consulta.FieldByName('ENF_ENTRADA').IsNull then
      raise Exception.CreateFmt(
        'A data de escrituração da nota fiscal de entrada %d não foi informada.',
        [AEnfRegistro]);
    Result.DataEscrituracao :=
      Consulta.FieldByName('ENF_ENTRADA').AsDateTime;
  finally
    Consulta.Free;
  end;
end;

class function TDebCredIbsCbs.CarregarDadosNota(
  const ANfRegistro: Integer; const AEmpresaCodigo: string): TDadosNota;
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT NF_STATUS_NFE, NF_CHAVE_NFE, NF_NOTANUMBER, CLI_CODIGO, ' +
      '       NF_EMISSAO, NF_FINALIDADE, NF_INTEGRADO ' +
      'FROM NF0001 ' +
      'WHERE NF_REGISTRO = :NF_REGISTRO ' +
      '  AND EMP_CODIGO = :EMP_CODIGO';
    Consulta.ParamByName('NF_REGISTRO').AsInteger := ANfRegistro;
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.Open;

    if Consulta.IsEmpty then
      raise Exception.CreateFmt(
        'A nota fiscal %d não foi localizada para a empresa %s.',
        [ANfRegistro, AEmpresaCodigo]);

    if Consulta.FieldByName('NF_STATUS_NFE').AsString <> 'A' then
      raise Exception.CreateFmt(
        'A nota fiscal %d ainda não está autorizada.',
        [ANfRegistro]);

    Result.ChaveAcesso :=
      Trim(Consulta.FieldByName('NF_CHAVE_NFE').AsString);
    if Length(Result.ChaveAcesso) <> 44 then
      raise Exception.CreateFmt(
        'A chave de acesso da nota fiscal %d é inválida.',
        [ANfRegistro]);

    Result.Numero := Consulta.FieldByName('NF_NOTANUMBER').AsString;
    Result.ClienteCodigo := Consulta.FieldByName('CLI_CODIGO').AsString;
    if Consulta.FieldByName('NF_EMISSAO').IsNull then
      raise Exception.CreateFmt(
        'A data de emissão da nota fiscal %d não foi informada.',
        [ANfRegistro]);
    Result.DataEmissao := Consulta.FieldByName('NF_EMISSAO').AsDateTime;
    Result.Finalidade :=
      Consulta.FieldByName('NF_FINALIDADE').AsInteger;
    Result.Integrada :=
      Consulta.FieldByName('NF_INTEGRADO').AsString = 'S';
  finally
    Consulta.Free;
  end;
end;

class function TDebCredIbsCbs.CarregarItemEntrada(
  const ADadosEntrada: TDadosEntrada; const AEmpresaCodigo: string;
  const ANumeroItem: Integer): TDadosItemEntrada;
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT FIRST 2 ENF_REGISTRO, ENF_QTDE ' +
      'FROM ENF_IT01 ' +
      'WHERE EMP_CODIGO = :EMP_CODIGO ' +
      '  AND FOR_CODIGO = :FOR_CODIGO ' +
      '  AND ENF_IT_NOTANUMBER = :ENF_NOTANUMBER ' +
      '  AND ENF_IT_DET_NITEM = :NUMERO_ITEM ' +
      'ORDER BY ENF_REGISTRO';
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.ParamByName('FOR_CODIGO').AsString :=
      ADadosEntrada.FornecedorCodigo;
    Consulta.ParamByName('ENF_NOTANUMBER').AsString :=
      ADadosEntrada.Numero;
    Consulta.ParamByName('NUMERO_ITEM').AsInteger := ANumeroItem;
    Consulta.Open;

    if Consulta.IsEmpty then
      raise Exception.CreateFmt(
        'O item %d da nota fiscal de entrada %s não foi localizado.',
        [ANumeroItem, ADadosEntrada.Numero]);

    Result.Registro :=
      Consulta.FieldByName('ENF_REGISTRO').AsInteger;
    Result.Quantidade.Informado :=
      not Consulta.FieldByName('ENF_QTDE').IsNull;
    if Result.Quantidade.Informado then
      Result.Quantidade.Valor :=
        Consulta.FieldByName('ENF_QTDE').AsFloat
    else
      Result.Quantidade.Valor := 0;

    Consulta.Next;
    if not Consulta.Eof then
      raise Exception.CreateFmt(
        'O item %d da nota fiscal de entrada %s possui mais de um registro correspondente.',
        [ANumeroItem, ADadosEntrada.Numero]);
  finally
    Consulta.Free;
  end;
end;

class function TDebCredIbsCbs.CarregarItemNota(
  const ADadosNota: TDadosNota; const AEmpresaCodigo: string;
  const ANumeroItem: Integer): TDadosItemNota;
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT FIRST 1 SKIP ' + IntToStr(ANumeroItem - 1) +
      '       IT.NF_REGISTRO, IT.NF_QTDE ' +
      'FROM NF_IT01 IT ' +
      'JOIN PED_IT01 PID ON PID.PRF_REGISTRO = IT.PRF_REGISTRO ' +
      '                  AND PID.EMP_CODIGO = IT.EMP_CODIGO ' +
      'WHERE IT.NF_IT_NOTANUMER = :NF_NOTANUMBER ' +
      '  AND IT.EMP_CODIGO = :EMP_CODIGO ' +
      '  AND EXISTS (SELECT 1 FROM PRD0000 PR ' +
      '              WHERE PR.PRD_REFER = IT.PRD_REFER ' +
      '                AND PR.PRD_STATUS = ''A'' ' +
      '                AND (:INTEGRADA = ''N'' OR PR.PRD_PRODSERV = ''P'')) ' +
      'ORDER BY PID.PED_CODIGO, PID.PRF_SEQUENCIA';
    Consulta.ParamByName('NF_NOTANUMBER').AsString := ADadosNota.Numero;
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    if ADadosNota.Integrada then
      Consulta.ParamByName('INTEGRADA').AsString := 'S'
    else
      Consulta.ParamByName('INTEGRADA').AsString := 'N';
    Consulta.Open;

    if Consulta.IsEmpty then
      raise Exception.CreateFmt(
        'O item %d da nota fiscal %s não foi localizado na mesma sequência do XML.',
        [ANumeroItem, ADadosNota.Numero]);

    Result.Registro :=
      Consulta.FieldByName('NF_REGISTRO').AsInteger;
    Result.Quantidade.Informado :=
      not Consulta.FieldByName('NF_QTDE').IsNull;
    if Result.Quantidade.Informado then
      Result.Quantidade.Valor :=
        Consulta.FieldByName('NF_QTDE').AsFloat
    else
      Result.Quantidade.Valor := 0;
  finally
    Consulta.Free;
  end;
end;

class function TDebCredIbsCbs.CarregarXmlEntrada(
  const AEnfRegistro: Integer; const AEmpresaCodigo: string): string;
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT ENF_XML ' +
      'FROM ENF0001 ' +
      'WHERE ENF_REGISTRO = :ENF_REGISTRO ' +
      '  AND EMP_CODIGO = :EMP_CODIGO';
    Consulta.ParamByName('ENF_REGISTRO').AsInteger := AEnfRegistro;
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.Open;

    if Consulta.IsEmpty or Consulta.FieldByName('ENF_XML').IsNull then
      raise Exception.CreateFmt(
        'O XML da nota fiscal de entrada %d não foi localizado.',
        [AEnfRegistro]);

    Result := Consulta.FieldByName('ENF_XML').AsString;
    if Trim(Result) = '' then
      raise Exception.CreateFmt(
        'O XML da nota fiscal de entrada %d está vazio.',
        [AEnfRegistro]);
  finally
    Consulta.Free;
  end;
end;

class function TDebCredIbsCbs.CarregarXmlAutorizado(
  const ANfRegistro: Integer; const AEmpresaCodigo: string): string;
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT FIRST 1 NFX_XML ' +
      'FROM NF0001_XML ' +
      'WHERE EMP_CODIGO = :EMP_CODIGO ' +
      '  AND NF_REGISTRO = :NF_REGISTRO ' +
      'ORDER BY NFX_REGISTRO DESC';
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.ParamByName('NF_REGISTRO').AsInteger := ANfRegistro;
    Consulta.Open;

    if Consulta.IsEmpty or Consulta.FieldByName('NFX_XML').IsNull then
      raise Exception.CreateFmt(
        'O XML autorizado da nota fiscal %d não foi localizado.',
        [ANfRegistro]);

    Result := Consulta.FieldByName('NFX_XML').AsString;
    if Trim(Result) = '' then
      raise Exception.CreateFmt(
        'O XML autorizado da nota fiscal %d está vazio.',
        [ANfRegistro]);
  finally
    Consulta.Free;
  end;
end;

class function TDebCredIbsCbs.CriarConsulta: TSQLQuery;
begin
  Result := TSQLQuery.Create(nil);
  Result.SQLConnection := DBInicio.MainDB;
end;

class procedure TDebCredIbsCbs.CancelarNotaDeSaida(const ANfRegistro: Integer;
  const AJustificativa: string);
var
  Comando: TSQLQuery;
  Consulta: TSQLQuery;
  EmpresaCodigo: string;
  JustificativaHistorico: string;
  LancamentosAnulados: Integer;
  LancamentosPendentes: Integer;
  LancamentosInvalidos: Integer;
  Transacao: TTransactionDesc;
  TransacaoPropria: Boolean;
  UsuarioCodigo: Integer;
begin
  if ANfRegistro <= 0 then
    raise EArgumentOutOfRangeException.Create(
      'O registro da nota fiscal deve ser maior que zero.');

  if Trim(AJustificativa) = '' then
    raise EArgumentException.Create(
      'A justificativa do cancelamento deve ser informada.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrão não foi identificada.');

  if not TryStrToInt(Trim(DBInicio.Usuario.CODIGO), UsuarioCodigo) or
     (UsuarioCodigo < 0) then
    raise Exception.Create('O usuário logado não foi identificado.');

  if not DBInicio.MainDB.Connected then
    raise Exception.Create(
      'A conexão padrão com o banco de dados não está ativa.');

  JustificativaHistorico := Copy(
    'Anulação automática pelo cancelamento da NF-e. Motivo: ' +
    Trim(AJustificativa), 1, 255);

  TransacaoPropria := not DBInicio.MainDB.InTransaction;
  if TransacaoPropria then
  begin
    Transacao.TransactionID := Integer(GetTickCount and $7FFFFFFF);
    if Transacao.TransactionID = 0 then
      Transacao.TransactionID := 1;
    Transacao.IsolationLevel := xilREADCOMMITTED;
    DBInicio.MainDB.StartTransaction(Transacao);
  end;

  Consulta := nil;
  Comando := nil;
  try
    try
      BloquearNota(ANfRegistro, EmpresaCodigo);

      Consulta := CriarConsulta;
      Consulta.SQL.Text :=
        'SELECT IBL.IBL_REGISTRO, IBL.IBL_SITUACAO ' +
        'FROM IBSCBS_DOCUMENTO_ITEM IDI ' +
        'JOIN IBSCBS_LANCAMENTO IBL ' +
        '  ON IBL.IDI_REGISTRO = IDI.IDI_REGISTRO ' +
        'WHERE IDI.EMP_CODIGO = :EMP_CODIGO ' +
        '  AND IDI.IDI_TIPO_FONTE = ''S'' ' +
        '  AND IDI.IDI_NF_REGISTRO = :NF_REGISTRO ' +
        '  AND IBL.IBL_NATUREZA = ''D''';
      Consulta.ParamByName('EMP_CODIGO').AsString := EmpresaCodigo;
      Consulta.ParamByName('NF_REGISTRO').AsInteger := ANfRegistro;
      Consulta.Open;

      LancamentosPendentes := 0;
      LancamentosAnulados := 0;
      LancamentosInvalidos := 0;
      while not Consulta.Eof do
      begin
        case Consulta.FieldByName('IBL_SITUACAO').AsString[1] of
          'P': Inc(LancamentosPendentes);
          'A': Inc(LancamentosAnulados);
        else
          Inc(LancamentosInvalidos);
        end;
        Consulta.Next;
      end;

      if LancamentosInvalidos > 0 then
        raise Exception.CreateFmt(
          'A nota fiscal %d possui %d débito(s) de IBS/CBS em situação incompatível com o cancelamento.',
          [ANfRegistro, LancamentosInvalidos]);

      if (LancamentosPendentes > 0) and (LancamentosAnulados > 0) then
        raise Exception.CreateFmt(
          'A nota fiscal %d possui uma anulação parcial de IBS/CBS (%d pendente(s) e %d anulado(s)).',
          [ANfRegistro, LancamentosPendentes, LancamentosAnulados]);

      if LancamentosPendentes > 0 then
      begin
        Comando := CriarConsulta;
        Consulta.First;
        while not Consulta.Eof do
        begin
          Comando.SQL.Text :=
            'UPDATE IBSCBS_LANCAMENTO ' +
            'SET IBL_SITUACAO = ''A'' ' +
            'WHERE IBL_REGISTRO = :IBL_REGISTRO ' +
            '  AND IBL_SITUACAO = ''P''';
          Comando.ParamByName('IBL_REGISTRO').AsInteger :=
            Consulta.FieldByName('IBL_REGISTRO').AsInteger;
          Comando.ExecSQL;
          if Comando.RowsAffected <> 1 then
            raise Exception.CreateFmt(
              'O débito de IBS/CBS %d não pôde ser anulado.',
              [Consulta.FieldByName('IBL_REGISTRO').AsInteger]);

          Comando.SQL.Text :=
            'INSERT INTO IBSCBS_LANCAMENTO_HISTORICO (' +
            '  IBH_REGISTRO, IBL_REGISTRO, IBH_SITUACAO_ANTERIOR, ' +
            '  IBH_SITUACAO_NOVA, IBH_ORIGEM, IBH_JUSTIFICATIVA, ' +
            '  USU_CODIGO) ' +
            'VALUES (' +
            '  :IBH_REGISTRO, :IBL_REGISTRO, ''P'', ' +
            '  ''A'', ''D'', :IBH_JUSTIFICATIVA, :USU_CODIGO)';
          Comando.ParamByName('IBH_REGISTRO').AsInteger :=
            ProximoRegistro('GEN_IBSCBS_IBH');
          Comando.ParamByName('IBL_REGISTRO').AsInteger :=
            Consulta.FieldByName('IBL_REGISTRO').AsInteger;
          Comando.ParamByName('IBH_JUSTIFICATIVA').AsString :=
            JustificativaHistorico;
          Comando.ParamByName('USU_CODIGO').AsInteger := UsuarioCodigo;
          Comando.ExecSQL;

          Consulta.Next;
        end;
      end;

      if TransacaoPropria then
        DBInicio.MainDB.Commit(Transacao);
    except
      if TransacaoPropria and DBInicio.MainDB.InTransaction then
        DBInicio.MainDB.Rollback(Transacao);
      raise;
    end;
  finally
    Comando.Free;
    Consulta.Free;
  end;
end;

class procedure TDebCredIbsCbs.CancelarItemNotaDeEntrada(
  const AEnfiRegistro: Integer);
var
  Comando: TSQLQuery;
  Consulta: TSQLQuery;
  CreditosApropriados: Integer;
  CreditosApropriar: Integer;
  CreditosEstornados: Integer;
  CreditosInvalidos: Integer;
  EmpresaCodigo: string;
  SituacaoAnterior: string;
  Transacao: TTransactionDesc;
  TransacaoPropria: Boolean;
  UsuarioCodigo: Integer;
begin
  if AEnfiRegistro <= 0 then
    raise EArgumentOutOfRangeException.Create(
      'O registro do item da nota fiscal de entrada deve ser maior que zero.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrão não foi identificada.');

  if not TryStrToInt(Trim(DBInicio.Usuario.CODIGO), UsuarioCodigo) or
     (UsuarioCodigo < 0) then
    raise Exception.Create('O usuário logado não foi identificado.');

  if not DBInicio.MainDB.Connected then
    raise Exception.Create(
      'A conexão padrão com o banco de dados não está ativa.');

  TransacaoPropria := not DBInicio.MainDB.InTransaction;
  if TransacaoPropria then
  begin
    Transacao.TransactionID := Integer(GetTickCount and $7FFFFFFF);
    if Transacao.TransactionID = 0 then
      Transacao.TransactionID := 1;
    Transacao.IsolationLevel := xilREADCOMMITTED;
    DBInicio.MainDB.StartTransaction(Transacao);
  end;

  Consulta := nil;
  Comando := nil;
  try
    try
      Consulta := CriarConsulta;
      Consulta.SQL.Text :=
        'SELECT IBL.IBL_REGISTRO, IBL.IBL_SITUACAO ' +
        'FROM IBSCBS_DOCUMENTO_ITEM IDI ' +
        'JOIN IBSCBS_LANCAMENTO IBL ' +
        '  ON IBL.IDI_REGISTRO = IDI.IDI_REGISTRO ' +
        'WHERE IDI.EMP_CODIGO = :EMP_CODIGO ' +
        '  AND IDI.IDI_TIPO_FONTE = ''E'' ' +
        '  AND IDI.IDI_ENFI_REGISTRO = :ENFI_REGISTRO ' +
        '  AND IBL.IBL_NATUREZA = ''C''';
      Consulta.ParamByName('EMP_CODIGO').AsString := EmpresaCodigo;
      Consulta.ParamByName('ENFI_REGISTRO').AsInteger := AEnfiRegistro;
      Consulta.Open;

      CreditosApropriar := 0;
      CreditosApropriados := 0;
      CreditosEstornados := 0;
      CreditosInvalidos := 0;
      while not Consulta.Eof do
      begin
        case Consulta.FieldByName('IBL_SITUACAO').AsString[1] of
          'A': Inc(CreditosApropriar);
          'P': Inc(CreditosApropriados);
          'E': Inc(CreditosEstornados);
        else
          Inc(CreditosInvalidos);
        end;
        Consulta.Next;
      end;

      if CreditosInvalidos > 0 then
        raise Exception.CreateFmt(
          'O item de entrada %d possui %d crédito(s) de IBS/CBS em situação incompatível com o cancelamento.',
          [AEnfiRegistro, CreditosInvalidos]);

      if ((CreditosApropriar > 0) or (CreditosApropriados > 0)) and
         (CreditosEstornados > 0) then
        raise Exception.CreateFmt(
          'O item de entrada %d possui um estorno parcial de IBS/CBS (%d a apropriar, %d apropriado(s) e %d estornado(s)).',
          [AEnfiRegistro, CreditosApropriar, CreditosApropriados,
           CreditosEstornados]);

      if (CreditosApropriar > 0) or (CreditosApropriados > 0) then
      begin
        Comando := CriarConsulta;
        Consulta.First;
        while not Consulta.Eof do
        begin
          SituacaoAnterior :=
            Consulta.FieldByName('IBL_SITUACAO').AsString;
          Comando.SQL.Text :=
            'UPDATE IBSCBS_LANCAMENTO ' +
            'SET IBL_SITUACAO = ''E'' ' +
            'WHERE IBL_REGISTRO = :IBL_REGISTRO ' +
            '  AND IBL_SITUACAO = :IBL_SITUACAO';
          Comando.ParamByName('IBL_REGISTRO').AsInteger :=
            Consulta.FieldByName('IBL_REGISTRO').AsInteger;
          Comando.ParamByName('IBL_SITUACAO').AsString :=
            SituacaoAnterior;
          Comando.ExecSQL;
          if Comando.RowsAffected <> 1 then
            raise Exception.CreateFmt(
              'O crédito de IBS/CBS %d não pôde ser estornado.',
              [Consulta.FieldByName('IBL_REGISTRO').AsInteger]);

          Comando.SQL.Text :=
            'INSERT INTO IBSCBS_LANCAMENTO_HISTORICO (' +
            '  IBH_REGISTRO, IBL_REGISTRO, IBH_SITUACAO_ANTERIOR, ' +
            '  IBH_SITUACAO_NOVA, IBH_ORIGEM, IBH_JUSTIFICATIVA, ' +
            '  USU_CODIGO) ' +
            'VALUES (' +
            '  :IBH_REGISTRO, :IBL_REGISTRO, :IBH_SITUACAO_ANTERIOR, ' +
            '  ''E'', ''D'', :IBH_JUSTIFICATIVA, :USU_CODIGO)';
          Comando.ParamByName('IBH_REGISTRO').AsInteger :=
            ProximoRegistro('GEN_IBSCBS_IBH');
          Comando.ParamByName('IBL_REGISTRO').AsInteger :=
            Consulta.FieldByName('IBL_REGISTRO').AsInteger;
          Comando.ParamByName('IBH_SITUACAO_ANTERIOR').AsString :=
            SituacaoAnterior;
          Comando.ParamByName('IBH_JUSTIFICATIVA').AsString :=
            'Estorno automático pela exclusão do item da NF-e de entrada.';
          Comando.ParamByName('USU_CODIGO').AsInteger := UsuarioCodigo;
          Comando.ExecSQL;

          Consulta.Next;
        end;
      end;

      if TransacaoPropria then
        DBInicio.MainDB.Commit(Transacao);
    except
      if TransacaoPropria and DBInicio.MainDB.InTransaction then
        DBInicio.MainDB.Rollback(Transacao);
      raise;
    end;
  finally
    Comando.Free;
    Consulta.Free;
  end;
end;

class procedure TDebCredIbsCbs.CancelarNotaDeEntrada(
  const AEnfRegistro: Integer);
var
  Comando: TSQLQuery;
  Consulta: TSQLQuery;
  CreditosApropriados: Integer;
  CreditosApropriar: Integer;
  CreditosEstornados: Integer;
  CreditosInvalidos: Integer;
  EmpresaCodigo: string;
  SituacaoAnterior: string;
  Transacao: TTransactionDesc;
  TransacaoPropria: Boolean;
  UsuarioCodigo: Integer;
begin
  if AEnfRegistro <= 0 then
    raise EArgumentOutOfRangeException.Create(
      'O registro da nota fiscal de entrada deve ser maior que zero.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrão não foi identificada.');

  if not TryStrToInt(Trim(DBInicio.Usuario.CODIGO), UsuarioCodigo) or
     (UsuarioCodigo < 0) then
    raise Exception.Create('O usuário logado não foi identificado.');

  if not DBInicio.MainDB.Connected then
    raise Exception.Create(
      'A conexão padrão com o banco de dados não está ativa.');

  TransacaoPropria := not DBInicio.MainDB.InTransaction;
  if TransacaoPropria then
  begin
    Transacao.TransactionID := Integer(GetTickCount and $7FFFFFFF);
    if Transacao.TransactionID = 0 then
      Transacao.TransactionID := 1;
    Transacao.IsolationLevel := xilREADCOMMITTED;
    DBInicio.MainDB.StartTransaction(Transacao);
  end;

  Consulta := nil;
  Comando := nil;
  try
    try
      Consulta := CriarConsulta;
      Consulta.SQL.Text :=
        'SELECT IBL.IBL_REGISTRO, IBL.IBL_SITUACAO ' +
        'FROM IBSCBS_DOCUMENTO_ITEM IDI ' +
        'JOIN IBSCBS_LANCAMENTO IBL ' +
        '  ON IBL.IDI_REGISTRO = IDI.IDI_REGISTRO ' +
        'WHERE IDI.EMP_CODIGO = :EMP_CODIGO ' +
        '  AND IDI.IDI_TIPO_FONTE = ''E'' ' +
        '  AND IDI.IDI_ENF_REGISTRO = :ENF_REGISTRO ' +
        '  AND IBL.IBL_NATUREZA = ''C''';
      Consulta.ParamByName('EMP_CODIGO').AsString := EmpresaCodigo;
      Consulta.ParamByName('ENF_REGISTRO').AsInteger := AEnfRegistro;
      Consulta.Open;

      CreditosApropriar := 0;
      CreditosApropriados := 0;
      CreditosEstornados := 0;
      CreditosInvalidos := 0;
      while not Consulta.Eof do
      begin
        case Consulta.FieldByName('IBL_SITUACAO').AsString[1] of
          'A': Inc(CreditosApropriar);
          'P': Inc(CreditosApropriados);
          'E': Inc(CreditosEstornados);
        else
          Inc(CreditosInvalidos);
        end;
        Consulta.Next;
      end;

      if CreditosInvalidos > 0 then
        raise Exception.CreateFmt(
          'A nota fiscal de entrada %d possui %d crédito(s) de IBS/CBS em situação incompatível com o cancelamento.',
          [AEnfRegistro, CreditosInvalidos]);

      if ((CreditosApropriar > 0) or (CreditosApropriados > 0)) and
         (CreditosEstornados > 0) then
        raise Exception.CreateFmt(
          'A nota fiscal de entrada %d possui um estorno parcial de IBS/CBS (%d a apropriar, %d apropriado(s) e %d estornado(s)).',
          [AEnfRegistro, CreditosApropriar, CreditosApropriados,
           CreditosEstornados]);

      if (CreditosApropriar > 0) or (CreditosApropriados > 0) then
      begin
        Comando := CriarConsulta;
        Consulta.First;
        while not Consulta.Eof do
        begin
          SituacaoAnterior :=
            Consulta.FieldByName('IBL_SITUACAO').AsString;
          Comando.SQL.Text :=
            'UPDATE IBSCBS_LANCAMENTO ' +
            'SET IBL_SITUACAO = ''E'' ' +
            'WHERE IBL_REGISTRO = :IBL_REGISTRO ' +
            '  AND IBL_SITUACAO = :IBL_SITUACAO';
          Comando.ParamByName('IBL_REGISTRO').AsInteger :=
            Consulta.FieldByName('IBL_REGISTRO').AsInteger;
          Comando.ParamByName('IBL_SITUACAO').AsString :=
            SituacaoAnterior;
          Comando.ExecSQL;
          if Comando.RowsAffected <> 1 then
            raise Exception.CreateFmt(
              'O crédito de IBS/CBS %d não pôde ser estornado.',
              [Consulta.FieldByName('IBL_REGISTRO').AsInteger]);

          Comando.SQL.Text :=
            'INSERT INTO IBSCBS_LANCAMENTO_HISTORICO (' +
            '  IBH_REGISTRO, IBL_REGISTRO, IBH_SITUACAO_ANTERIOR, ' +
            '  IBH_SITUACAO_NOVA, IBH_ORIGEM, IBH_JUSTIFICATIVA, ' +
            '  USU_CODIGO) ' +
            'VALUES (' +
            '  :IBH_REGISTRO, :IBL_REGISTRO, :IBH_SITUACAO_ANTERIOR, ' +
            '  ''E'', ''D'', :IBH_JUSTIFICATIVA, :USU_CODIGO)';
          Comando.ParamByName('IBH_REGISTRO').AsInteger :=
            ProximoRegistro('GEN_IBSCBS_IBH');
          Comando.ParamByName('IBL_REGISTRO').AsInteger :=
            Consulta.FieldByName('IBL_REGISTRO').AsInteger;
          Comando.ParamByName('IBH_SITUACAO_ANTERIOR').AsString :=
            SituacaoAnterior;
          Comando.ParamByName('IBH_JUSTIFICATIVA').AsString :=
            'Estorno automático pela exclusão da NF-e de entrada.';
          Comando.ParamByName('USU_CODIGO').AsInteger := UsuarioCodigo;
          Comando.ExecSQL;

          Consulta.Next;
        end;
      end;

      if TransacaoPropria then
        DBInicio.MainDB.Commit(Transacao);
    except
      if TransacaoPropria and DBInicio.MainDB.InTransaction then
        DBInicio.MainDB.Rollback(Transacao);
      raise;
    end;
  finally
    Comando.Free;
    Consulta.Free;
  end;
end;

class procedure TDebCredIbsCbs.VerificarEntradaPendente(
  const AEnfRegistro: Integer);
var
  ChaveAcessoXml: string;
  Comando: TSQLQuery;
  Competencia: string;
  Consulta: TSQLQuery;
  DadosEntrada: TDadosEntrada;
  Detalhe: string;
  EmpresaCodigo: string;
  FinalidadeXml: Integer;
  Itens: TItensXml;
  Transacao: TTransactionDesc;
  TransacaoPropria: Boolean;
  UsuarioCodigo: Integer;
  XmlEntrada: string;
begin
  if AEnfRegistro <= 0 then
    raise EArgumentOutOfRangeException.Create(
      'O registro da nota fiscal de entrada deve ser maior que zero.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrão não foi identificada.');

  if not TryStrToInt(Trim(DBInicio.Usuario.CODIGO), UsuarioCodigo) or
     (UsuarioCodigo < 0) then
    raise Exception.Create('O usuário logado não foi identificado.');

  if not DBInicio.MainDB.Connected then
    raise Exception.Create(
      'A conexão padrão com o banco de dados não está ativa.');

  TransacaoPropria := not DBInicio.MainDB.InTransaction;
  if TransacaoPropria then
  begin
    Transacao.TransactionID := Integer(GetTickCount and $7FFFFFFF);
    if Transacao.TransactionID = 0 then
      Transacao.TransactionID := 1;
    Transacao.IsolationLevel := xilREADCOMMITTED;
    DBInicio.MainDB.StartTransaction(Transacao);
  end;

  try
    BloquearEntrada(AEnfRegistro, EmpresaCodigo);
    Consulta := CriarConsulta;
    try
      Consulta.SQL.Text :=
        'SELECT IEC_SITUACAO FROM IBSCBS_ENTRADA_CONTROLE ' +
        'WHERE ENF_REGISTRO = :ENF_REGISTRO';
      Consulta.ParamByName('ENF_REGISTRO').AsInteger := AEnfRegistro;
      Consulta.Open;
      if Consulta.IsEmpty then
        raise Exception.CreateFmt(
          'A entrada %d não possui controle de pendência IBS/CBS.',
          [AEnfRegistro]);
      if Consulta.FieldByName('IEC_SITUACAO').AsString <> 'P' then
        raise Exception.CreateFmt(
          'A entrada %d não está na situação pendente para verificação.',
          [AEnfRegistro]);
    finally
      Consulta.Free;
    end;

    DadosEntrada := CarregarDadosEntrada(AEnfRegistro, EmpresaCodigo);
    XmlEntrada := CarregarXmlEntrada(AEnfRegistro, EmpresaCodigo);
    Itens := InterpretarXml(XmlEntrada, FinalidadeXml, Competencia,
      ChaveAcessoXml);
    if ChaveAcessoXml <> DadosEntrada.ChaveAcesso then
      raise Exception.CreateFmt(
        'A chave de acesso do XML diverge da nota fiscal de entrada %d.',
        [AEnfRegistro]);

    if FinalidadeXml = 4 then
      Detalhe := 'Devolução identificada; análise e vínculo pendentes.'
    else
    begin
      NotaDeEntrada(AEnfRegistro);
      if Length(Itens) = 0 then
        Detalhe := 'XML sem itens IBS/CBS; análise da entrada pendente.'
      else
        Detalhe := 'IBS/CBS processado; análise da entrada pendente.';
    end;

    Comando := CriarConsulta;
    try
      Comando.SQL.Text :=
        'UPDATE IBSCBS_ENTRADA_CONTROLE ' +
        'SET IEC_DETALHE = :IEC_DETALHE, ' +
        '    IEC_DATA_ATUALIZACAO = CURRENT_TIMESTAMP, ' +
        '    USU_CODIGO = :USU_CODIGO ' +
        'WHERE ENF_REGISTRO = :ENF_REGISTRO AND IEC_SITUACAO = ''P''';
      Comando.ParamByName('IEC_DETALHE').AsString := Detalhe;
      Comando.ParamByName('USU_CODIGO').AsInteger := UsuarioCodigo;
      Comando.ParamByName('ENF_REGISTRO').AsInteger := AEnfRegistro;
      Comando.ExecSQL;
      if Comando.RowsAffected <> 1 then
        raise Exception.CreateFmt(
          'A pendência da entrada %d foi alterada durante a verificação.',
          [AEnfRegistro]);
    finally
      Comando.Free;
    end;

    if TransacaoPropria then
      DBInicio.MainDB.Commit(Transacao);
  except
    if TransacaoPropria and DBInicio.MainDB.InTransaction then
      DBInicio.MainDB.Rollback(Transacao);
    raise;
  end;
end;

class procedure TDebCredIbsCbs.NotaDeEntrada(
  const AEnfRegistro: Integer);
var
  ChaveAcessoXml: string;
  Competencia: string;
  DadosEntrada: TDadosEntrada;
  EmpresaCodigo: string;
  FinalidadeXml: Integer;
  HistoricosPersistidos: Integer;
  I: Integer;
  Itens: TItensXml;
  LancamentosEsperados: Integer;
  LancamentosPersistidos: Integer;
  QuantidadePersistida: Integer;
  Transacao: TTransactionDesc;
  TransacaoPropria: Boolean;
  UsuarioCodigo: Integer;
  XmlEntrada: string;
begin
  if AEnfRegistro <= 0 then
    raise EArgumentOutOfRangeException.Create(
      'O registro da nota fiscal de entrada deve ser maior que zero.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrão não foi identificada.');

  if not TryStrToInt(Trim(DBInicio.Usuario.CODIGO), UsuarioCodigo) or
     (UsuarioCodigo < 0) then
    raise Exception.Create('O usuário logado não foi identificado.');

  if not DBInicio.MainDB.Connected then
    raise Exception.Create(
      'A conexão padrão com o banco de dados não está ativa.');

  DadosEntrada := CarregarDadosEntrada(AEnfRegistro, EmpresaCodigo);
  XmlEntrada := CarregarXmlEntrada(AEnfRegistro, EmpresaCodigo);
  Itens := InterpretarXml(XmlEntrada, FinalidadeXml, Competencia,
    ChaveAcessoXml);

  if ChaveAcessoXml <> DadosEntrada.ChaveAcesso then
    raise Exception.CreateFmt(
      'A chave de acesso do XML diverge da nota fiscal de entrada %d.',
      [AEnfRegistro]);

  if Length(Itens) = 0 then
    Exit;

  if FinalidadeXml <> 1 then
    raise Exception.CreateFmt(
      'A finalidade %d da NF-e de entrada ainda não é suportada pelo controle de IBS/CBS.',
      [FinalidadeXml]);

  LancamentosEsperados := 0;
  for I := 0 to High(Itens) do
    Inc(LancamentosEsperados, Length(Itens[I].Lancamentos));

  TransacaoPropria := not DBInicio.MainDB.InTransaction;
  if TransacaoPropria then
  begin
    Transacao.TransactionID := Integer(GetTickCount and $7FFFFFFF);
    if Transacao.TransactionID = 0 then
      Transacao.TransactionID := 1;
    Transacao.IsolationLevel := xilREADCOMMITTED;
    DBInicio.MainDB.StartTransaction(Transacao);
  end;

  try
    BloquearEntrada(AEnfRegistro, EmpresaCodigo);
    ObterQuantidadesPersistidasEntrada(AEnfRegistro, EmpresaCodigo,
      QuantidadePersistida, LancamentosPersistidos,
      HistoricosPersistidos);

    if QuantidadePersistida > 0 then
    begin
      if (QuantidadePersistida <> Length(Itens)) or
         (LancamentosPersistidos <> LancamentosEsperados) or
         (HistoricosPersistidos < LancamentosEsperados) then
        raise Exception.CreateFmt(
          'A nota fiscal de entrada %d possui uma gravação parcial de IBS/CBS ' +
          '(%d/%d itens, %d/%d lançamentos e %d históricos para ao menos %d esperados).',
          [AEnfRegistro, QuantidadePersistida, Length(Itens),
           LancamentosPersistidos, LancamentosEsperados,
           HistoricosPersistidos, LancamentosEsperados]);
    end
    else if (LancamentosPersistidos > 0) or (HistoricosPersistidos > 0) then
      raise Exception.CreateFmt(
        'A nota fiscal de entrada %d possui lançamentos de IBS/CBS sem o item proprietário.',
        [AEnfRegistro])
    else
      PersistirItensEntrada(Itens, DadosEntrada, EmpresaCodigo,
        Competencia, AEnfRegistro, UsuarioCodigo);

    if TransacaoPropria then
      DBInicio.MainDB.Commit(Transacao);
  except
    if TransacaoPropria and DBInicio.MainDB.InTransaction then
      DBInicio.MainDB.Rollback(Transacao);
    raise;
  end;
end;

class procedure TDebCredIbsCbs.NotaDeSaida(const ANfRegistro: Integer);
var
  Competencia: string;
  DadosNota: TDadosNota;
  EmpresaCodigo: string;
  FinalidadeXml: Integer;
  HistoricosPersistidos: Integer;
  Itens: TItensXml;
  ChaveAcessoXml: string;
  LancamentosEsperados: Integer;
  LancamentosPersistidos: Integer;
  QuantidadePersistida: Integer;
  Transacao: TTransactionDesc;
  TransacaoPropria: Boolean;
  UsuarioCodigo: Integer;
  XmlAutorizado: string;
  I: Integer;
begin
  if ANfRegistro <= 0 then
    raise EArgumentOutOfRangeException.Create(
      'O registro da nota fiscal deve ser maior que zero.');

  EmpresaCodigo := Trim(DBInicio.Empresa.EMP_CODIGO);
  if EmpresaCodigo = '' then
    raise Exception.Create('A empresa padrão não foi identificada.');

  if not TryStrToInt(Trim(DBInicio.Usuario.CODIGO), UsuarioCodigo) or
     (UsuarioCodigo < 0) then
    raise Exception.Create('O usuário logado não foi identificado.');

  if not DBInicio.MainDB.Connected then
    raise Exception.Create(
      'A conexão padrão com o banco de dados não está ativa.');

  DadosNota := CarregarDadosNota(ANfRegistro, EmpresaCodigo);
  XmlAutorizado := CarregarXmlAutorizado(ANfRegistro, EmpresaCodigo);
  Itens := InterpretarXml(XmlAutorizado, FinalidadeXml, Competencia,
    ChaveAcessoXml);

  if ChaveAcessoXml <> DadosNota.ChaveAcesso then
    raise Exception.CreateFmt(
      'A chave de acesso do XML diverge da nota fiscal %d.',
      [ANfRegistro]);

  if Length(Itens) = 0 then
    Exit;

  if FinalidadeXml <> 1 then
    raise Exception.CreateFmt(
      'A finalidade %d da NF-e ainda não é suportada pelo controle de IBS/CBS.',
      [FinalidadeXml]);

  if (DadosNota.Finalidade > 0) and
     (DadosNota.Finalidade <> FinalidadeXml) then
    raise Exception.CreateFmt(
      'A finalidade da nota fiscal %d diverge do XML autorizado.',
      [ANfRegistro]);

  LancamentosEsperados := 0;
  for I := 0 to High(Itens) do
    Inc(LancamentosEsperados, Length(Itens[I].Lancamentos));

  TransacaoPropria := not DBInicio.MainDB.InTransaction;
  if TransacaoPropria then
  begin
    Transacao.TransactionID := Integer(GetTickCount and $7FFFFFFF);
    if Transacao.TransactionID = 0 then
      Transacao.TransactionID := 1;
    Transacao.IsolationLevel := xilREADCOMMITTED;
    DBInicio.MainDB.StartTransaction(Transacao);
  end;

  try
    BloquearNota(ANfRegistro, EmpresaCodigo);
    ObterQuantidadesPersistidas(ANfRegistro, EmpresaCodigo,
      QuantidadePersistida, LancamentosPersistidos,
      HistoricosPersistidos);

    if QuantidadePersistida > 0 then
    begin
      if (QuantidadePersistida <> Length(Itens)) or
         (LancamentosPersistidos <> LancamentosEsperados) or
         (HistoricosPersistidos < LancamentosEsperados) then
        raise Exception.CreateFmt(
          'A nota fiscal %d possui uma gravação parcial de IBS/CBS ' +
          '(%d/%d itens, %d/%d lançamentos e %d históricos para ao menos %d esperados).',
          [ANfRegistro, QuantidadePersistida, Length(Itens),
           LancamentosPersistidos, LancamentosEsperados,
           HistoricosPersistidos, LancamentosEsperados]);
    end
    else if (LancamentosPersistidos > 0) or (HistoricosPersistidos > 0) then
      raise Exception.CreateFmt(
        'A nota fiscal %d possui lançamentos de IBS/CBS sem o item proprietário.',
        [ANfRegistro])
    else
      PersistirItens(Itens, DadosNota, EmpresaCodigo, Competencia,
        ANfRegistro, UsuarioCodigo);

    if TransacaoPropria then
      DBInicio.MainDB.Commit(Transacao);
  except
    if TransacaoPropria and DBInicio.MainDB.InTransaction then
      DBInicio.MainDB.Rollback(Transacao);
    raise;
  end;
end;

class function TDebCredIbsCbs.InterpretarXml(const AXml: string;
  out AFinalidade: Integer; out ACompetencia,
  AChaveAcesso: string): TItensXml;
var
  AtributoId: IXMLNode;
  DataEmissao: string;
  Detalhes: TXmlNodeArray;
  Documento: IXMLDocument;
  Grupo: IXMLNode;
  GrupoRegular: IXMLNode;
  I: Integer;
  Ide: IXMLNode;
  Imposto: IXMLNode;
  InfNFe: IXMLNode;
  Item: TItemXml;
  NoRaiz: IXMLNode;
begin
  SetLength(Result, 0);
  SetLength(Detalhes, 0);
  Documento := TXMLDocument.Create(nil);
  Documento.LoadFromXML(AXml);
  Documento.Active := True;
  NoRaiz := Documento.DocumentElement;
  if not Assigned(NoRaiz) then
    raise Exception.Create('O XML autorizado não possui elemento raiz.');

  InfNFe := Descendente(NoRaiz, 'infNFe');
  if not Assigned(InfNFe) then
    raise Exception.Create(
      'O grupo infNFe não foi localizado no XML autorizado.');
  AtributoId := InfNFe.AttributeNodes.FindNode('Id');
  if not Assigned(AtributoId) then
    raise Exception.Create(
      'O identificador da NF-e não foi localizado no XML autorizado.');
  AChaveAcesso := Trim(AtributoId.Text);
  if SameText(Copy(AChaveAcesso, 1, 3), 'NFe') then
    Delete(AChaveAcesso, 1, 3);
  if Length(AChaveAcesso) <> 44 then
    raise Exception.Create(
      'A chave de acesso é inválida no XML autorizado.');

  Ide := Descendente(NoRaiz, 'ide');
  if not Assigned(Ide) then
    raise Exception.Create('O grupo ide não foi localizado no XML autorizado.');

  AFinalidade := StrToIntDef(TextoFilho(Ide, 'finNFe', True), 0);
  if AFinalidade = 0 then
    raise Exception.Create('A finalidade da NF-e é inválida no XML autorizado.');

  DataEmissao := TextoFilho(Ide, 'dhEmi', False);
  if DataEmissao = '' then
    DataEmissao := TextoFilho(Ide, 'dEmi', True);
  if (Length(DataEmissao) < 7) or (DataEmissao[5] <> '-') then
    raise Exception.Create(
      'A data de emissão é inválida no XML autorizado.');
  ACompetencia := Copy(DataEmissao, 1, 7);

  ColetarNos(NoRaiz, 'det', Detalhes);
  for I := 0 to High(Detalhes) do
  begin
    Imposto := Filho(Detalhes[I], 'imposto');
    Grupo := Filho(Imposto, 'IBSCBS');
    if not Assigned(Grupo) then
      Continue;

    ValidarFilhos(Grupo, ['CST', 'cClassTrib', 'gIBSCBS'], 'IBSCBS');
    Item.Numero := NumeroItem(Detalhes[I]);
    Item.Cst := TextoFilho(Grupo, 'CST', True);
    Item.ClasseTributaria :=
      TextoFilho(Grupo, 'cClassTrib', True);
    if Length(Item.Cst) <> 3 then
      raise Exception.CreateFmt(
        'O CST do item %d deve possuir três caracteres.', [Item.Numero]);
    if Length(Item.ClasseTributaria) <> 6 then
      raise Exception.CreateFmt(
        'O cClassTrib do item %d deve possuir seis caracteres.',
        [Item.Numero]);

    GrupoRegular := Filho(Grupo, 'gIBSCBS');
    if not Assigned(GrupoRegular) then
      raise Exception.CreateFmt(
        'O grupo gIBSCBS do item %d não foi localizado.', [Item.Numero]);
    ValidarFilhos(GrupoRegular,
      ['vBC', 'gIBSUF', 'gIBSMun', 'vIBS', 'gCBS'], 'gIBSCBS');

    Item.BaseCalculo := LerDecimal(GrupoRegular, 'vBC', True);
    SetLength(Item.Lancamentos, 0);
    AdicionarLancamento(Item, Filho(GrupoRegular, 'gIBSUF'),
      'U', 'pIBSUF', 'vIBSUF');
    AdicionarLancamento(Item, Filho(GrupoRegular, 'gIBSMun'),
      'M', 'pIBSMun', 'vIBSMun');
    AdicionarLancamento(Item, Filho(GrupoRegular, 'gCBS'),
      'C', 'pCBS', 'vCBS');

    if Length(Item.Lancamentos) = 0 then
      raise Exception.CreateFmt(
        'O item %d possui IBS/CBS sem componente regular.', [Item.Numero]);

    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Item;
  end;
end;

class procedure TDebCredIbsCbs.ObterQuantidadesPersistidasEntrada(
  const AEnfRegistro: Integer; const AEmpresaCodigo: string;
  out AItens, ALancamentos, AHistoricos: Integer);
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT COUNT(DISTINCT IDI.IDI_REGISTRO) AS ITENS, ' +
      '       COUNT(DISTINCT IBL.IBL_REGISTRO) AS LANCAMENTOS, ' +
      '       COUNT(DISTINCT IBH.IBH_REGISTRO) AS HISTORICOS ' +
      'FROM IBSCBS_DOCUMENTO_ITEM IDI ' +
      'LEFT JOIN IBSCBS_LANCAMENTO IBL ' +
      '  ON IBL.IDI_REGISTRO = IDI.IDI_REGISTRO ' +
      'LEFT JOIN IBSCBS_LANCAMENTO_HISTORICO IBH ' +
      '  ON IBH.IBL_REGISTRO = IBL.IBL_REGISTRO ' +
      'WHERE IDI.EMP_CODIGO = :EMP_CODIGO ' +
      '  AND IDI.IDI_TIPO_FONTE = ''E'' ' +
      '  AND IDI.IDI_ENF_REGISTRO = :ENF_REGISTRO';
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.ParamByName('ENF_REGISTRO').AsInteger := AEnfRegistro;
    Consulta.Open;
    AItens := Consulta.FieldByName('ITENS').AsInteger;
    ALancamentos := Consulta.FieldByName('LANCAMENTOS').AsInteger;
    AHistoricos := Consulta.FieldByName('HISTORICOS').AsInteger;
  finally
    Consulta.Free;
  end;
end;

class procedure TDebCredIbsCbs.ObterQuantidadesPersistidas(
  const ANfRegistro: Integer; const AEmpresaCodigo: string;
  out AItens, ALancamentos, AHistoricos: Integer);
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT COUNT(DISTINCT IDI.IDI_REGISTRO) AS ITENS, ' +
      '       COUNT(DISTINCT IBL.IBL_REGISTRO) AS LANCAMENTOS, ' +
      '       COUNT(DISTINCT IBH.IBH_REGISTRO) AS HISTORICOS ' +
      'FROM IBSCBS_DOCUMENTO_ITEM IDI ' +
      'LEFT JOIN IBSCBS_LANCAMENTO IBL ' +
      '  ON IBL.IDI_REGISTRO = IDI.IDI_REGISTRO ' +
      'LEFT JOIN IBSCBS_LANCAMENTO_HISTORICO IBH ' +
      '  ON IBH.IBL_REGISTRO = IBL.IBL_REGISTRO ' +
      'WHERE IDI.EMP_CODIGO = :EMP_CODIGO ' +
      '  AND IDI.IDI_TIPO_FONTE = ''S'' ' +
      '  AND IDI.IDI_NF_REGISTRO = :NF_REGISTRO';
    Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
    Consulta.ParamByName('NF_REGISTRO').AsInteger := ANfRegistro;
    Consulta.Open;
    AItens := Consulta.FieldByName('ITENS').AsInteger;
    ALancamentos := Consulta.FieldByName('LANCAMENTOS').AsInteger;
    AHistoricos := Consulta.FieldByName('HISTORICOS').AsInteger;
  finally
    Consulta.Free;
  end;
end;

class procedure TDebCredIbsCbs.PersistirItensEntrada(
  const AItens: TItensXml; const ADadosEntrada: TDadosEntrada;
  const AEmpresaCodigo, ACompetencia: string;
  const AEnfRegistro, AUsuarioCodigo: Integer);
var
  Consulta: TSQLQuery;
  DadosItem: TDadosItemEntrada;
  I: Integer;
  IdDocumentoItem: Integer;
  IdLancamento: Integer;
  J: Integer;
begin
  Consulta := CriarConsulta;
  try
    for I := 0 to High(AItens) do
    begin
      DadosItem := CarregarItemEntrada(
        ADadosEntrada, AEmpresaCodigo, AItens[I].Numero);
      IdDocumentoItem := ProximoRegistro('GEN_IBSCBS_IDI');

      Consulta.SQL.Text :=
        'INSERT INTO IBSCBS_DOCUMENTO_ITEM (' +
        '  IDI_REGISTRO, EMP_CODIGO, IDI_TIPO_FONTE, ' +
        '  IDI_ENF_REGISTRO, IDI_ENFI_REGISTRO, IDI_CHAVE_ACESSO, ' +
        '  IDI_NUMERO_ITEM, FOR_CODIGO, IDI_DATA_DOCUMENTO, ' +
        '  IDI_DATA_ESCRITURACAO, IDI_FINALIDADE_NFE, ' +
        '  IDI_CST, IDI_CCLASSTRIB, IDI_BASE_CALCULO, ' +
        '  IDI_QUANTIDADE, IDI_COMPETENCIA, USU_CODIGO) ' +
        'VALUES (' +
        '  :IDI_REGISTRO, :EMP_CODIGO, ''E'', ' +
        '  :IDI_ENF_REGISTRO, :IDI_ENFI_REGISTRO, :IDI_CHAVE_ACESSO, ' +
        '  :IDI_NUMERO_ITEM, :FOR_CODIGO, :IDI_DATA_DOCUMENTO, ' +
        '  :IDI_DATA_ESCRITURACAO, 1, ' +
        '  :IDI_CST, :IDI_CCLASSTRIB, :IDI_BASE_CALCULO, ' +
        '  :IDI_QUANTIDADE, :IDI_COMPETENCIA, :USU_CODIGO)';
      Consulta.ParamByName('IDI_REGISTRO').AsInteger := IdDocumentoItem;
      Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
      Consulta.ParamByName('IDI_ENF_REGISTRO').AsInteger := AEnfRegistro;
      Consulta.ParamByName('IDI_ENFI_REGISTRO').AsInteger :=
        DadosItem.Registro;
      Consulta.ParamByName('IDI_CHAVE_ACESSO').AsString :=
        ADadosEntrada.ChaveAcesso;
      Consulta.ParamByName('IDI_NUMERO_ITEM').AsInteger :=
        AItens[I].Numero;
      Consulta.ParamByName('FOR_CODIGO').AsString :=
        ADadosEntrada.FornecedorCodigo;
      Consulta.ParamByName('IDI_DATA_DOCUMENTO').AsDateTime :=
        ADadosEntrada.DataEmissao;
      Consulta.ParamByName('IDI_DATA_ESCRITURACAO').AsDateTime :=
        ADadosEntrada.DataEscrituracao;
      Consulta.ParamByName('IDI_CST').AsString := AItens[I].Cst;
      Consulta.ParamByName('IDI_CCLASSTRIB').AsString :=
        AItens[I].ClasseTributaria;
      AtribuirValorOpcional(
        Consulta.ParamByName('IDI_BASE_CALCULO'), AItens[I].BaseCalculo);
      AtribuirValorOpcional(
        Consulta.ParamByName('IDI_QUANTIDADE'), DadosItem.Quantidade);
      Consulta.ParamByName('IDI_COMPETENCIA').AsString := ACompetencia;
      Consulta.ParamByName('USU_CODIGO').AsInteger := AUsuarioCodigo;
      Consulta.ExecSQL;

      for J := 0 to High(AItens[I].Lancamentos) do
      begin
        IdLancamento := ProximoRegistro('GEN_IBSCBS_IBL');
        Consulta.SQL.Text :=
          'INSERT INTO IBSCBS_LANCAMENTO (' +
          '  IBL_REGISTRO, IDI_REGISTRO, IBL_TRIBUTO, ' +
          '  IBL_COMPONENTE, IBL_NATUREZA, IBL_ORIGEM, ' +
          '  IBL_ALIQUOTA, IBL_PERC_DIFERIMENTO, ' +
          '  IBL_VALOR_DIFERIMENTO, IBL_VALOR_DEV_TRIBUTO, ' +
          '  IBL_PERC_REDUCAO_ALIQ, IBL_ALIQUOTA_EFETIVA, ' +
          '  IBL_VALOR_TRIBUTO, IBL_SITUACAO, USU_CODIGO) ' +
          'VALUES (' +
          '  :IBL_REGISTRO, :IDI_REGISTRO, :IBL_TRIBUTO, ' +
          '  ''RG'', ''C'', ''COM'', ' +
          '  :IBL_ALIQUOTA, :IBL_PERC_DIFERIMENTO, ' +
          '  :IBL_VALOR_DIFERIMENTO, :IBL_VALOR_DEV_TRIBUTO, ' +
          '  :IBL_PERC_REDUCAO_ALIQ, :IBL_ALIQUOTA_EFETIVA, ' +
          '  :IBL_VALOR_TRIBUTO, ''A'', :USU_CODIGO)';
        Consulta.ParamByName('IBL_REGISTRO').AsInteger := IdLancamento;
        Consulta.ParamByName('IDI_REGISTRO').AsInteger := IdDocumentoItem;
        Consulta.ParamByName('IBL_TRIBUTO').AsString :=
          AItens[I].Lancamentos[J].Tributo;
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_ALIQUOTA'),
          AItens[I].Lancamentos[J].Aliquota);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_PERC_DIFERIMENTO'),
          AItens[I].Lancamentos[J].PercentualDiferimento);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_VALOR_DIFERIMENTO'),
          AItens[I].Lancamentos[J].ValorDiferimento);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_VALOR_DEV_TRIBUTO'),
          AItens[I].Lancamentos[J].ValorDevolvido);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_PERC_REDUCAO_ALIQ'),
          AItens[I].Lancamentos[J].PercentualReducao);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_ALIQUOTA_EFETIVA'),
          AItens[I].Lancamentos[J].AliquotaEfetiva);
        Consulta.ParamByName('IBL_VALOR_TRIBUTO').AsFloat :=
          AItens[I].Lancamentos[J].ValorTributo;
        Consulta.ParamByName('USU_CODIGO').AsInteger := AUsuarioCodigo;
        Consulta.ExecSQL;

        Consulta.SQL.Text :=
          'INSERT INTO IBSCBS_LANCAMENTO_HISTORICO (' +
          '  IBH_REGISTRO, IBL_REGISTRO, IBH_SITUACAO_ANTERIOR, ' +
          '  IBH_SITUACAO_NOVA, IBH_ORIGEM, IBH_JUSTIFICATIVA, ' +
          '  USU_CODIGO) ' +
          'VALUES (' +
          '  :IBH_REGISTRO, :IBL_REGISTRO, NULL, ' +
          '  ''A'', ''D'', :IBH_JUSTIFICATIVA, :USU_CODIGO)';
        Consulta.ParamByName('IBH_REGISTRO').AsInteger :=
          ProximoRegistro('GEN_IBSCBS_IBH');
        Consulta.ParamByName('IBL_REGISTRO').AsInteger := IdLancamento;
        Consulta.ParamByName('IBH_JUSTIFICATIVA').AsString :=
          'Criação automática pela escrituração da NF-e de entrada.';
        Consulta.ParamByName('USU_CODIGO').AsInteger := AUsuarioCodigo;
        Consulta.ExecSQL;
      end;
    end;
  finally
    Consulta.Free;
  end;
end;

class procedure TDebCredIbsCbs.PersistirItens(const AItens: TItensXml;
  const ADadosNota: TDadosNota; const AEmpresaCodigo,
  ACompetencia: string; const ANfRegistro, AUsuarioCodigo: Integer);
var
  DadosItem: TDadosItemNota;
  I: Integer;
  IdDocumentoItem: Integer;
  IdLancamento: Integer;
  J: Integer;
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    for I := 0 to High(AItens) do
    begin
      DadosItem :=
        CarregarItemNota(ADadosNota, AEmpresaCodigo, AItens[I].Numero);
      IdDocumentoItem := ProximoRegistro('GEN_IBSCBS_IDI');

      Consulta.SQL.Text :=
        'INSERT INTO IBSCBS_DOCUMENTO_ITEM (' +
        '  IDI_REGISTRO, EMP_CODIGO, IDI_TIPO_FONTE, ' +
        '  IDI_NF_REGISTRO, IDI_NFI_REGISTRO, IDI_CHAVE_ACESSO, ' +
        '  IDI_NUMERO_ITEM, CLI_CODIGO, IDI_DATA_DOCUMENTO, ' +
        '  IDI_FINALIDADE_NFE, IDI_CST, IDI_CCLASSTRIB, ' +
        '  IDI_BASE_CALCULO, IDI_QUANTIDADE, IDI_COMPETENCIA, ' +
        '  USU_CODIGO) ' +
        'VALUES (' +
        '  :IDI_REGISTRO, :EMP_CODIGO, ''S'', ' +
        '  :IDI_NF_REGISTRO, :IDI_NFI_REGISTRO, :IDI_CHAVE_ACESSO, ' +
        '  :IDI_NUMERO_ITEM, :CLI_CODIGO, :IDI_DATA_DOCUMENTO, ' +
        '  :IDI_FINALIDADE_NFE, :IDI_CST, :IDI_CCLASSTRIB, ' +
        '  :IDI_BASE_CALCULO, :IDI_QUANTIDADE, :IDI_COMPETENCIA, ' +
        '  :USU_CODIGO)';
      Consulta.ParamByName('IDI_REGISTRO').AsInteger := IdDocumentoItem;
      Consulta.ParamByName('EMP_CODIGO').AsString := AEmpresaCodigo;
      Consulta.ParamByName('IDI_NF_REGISTRO').AsInteger := ANfRegistro;
      Consulta.ParamByName('IDI_NFI_REGISTRO').AsInteger :=
        DadosItem.Registro;
      Consulta.ParamByName('IDI_CHAVE_ACESSO').AsString :=
        ADadosNota.ChaveAcesso;
      Consulta.ParamByName('IDI_NUMERO_ITEM').AsInteger :=
        AItens[I].Numero;
      Consulta.ParamByName('CLI_CODIGO').AsString :=
        ADadosNota.ClienteCodigo;
      Consulta.ParamByName('IDI_DATA_DOCUMENTO').AsDateTime :=
        ADadosNota.DataEmissao;
      Consulta.ParamByName('IDI_FINALIDADE_NFE').AsInteger := 1;
      Consulta.ParamByName('IDI_CST').AsString := AItens[I].Cst;
      Consulta.ParamByName('IDI_CCLASSTRIB').AsString :=
        AItens[I].ClasseTributaria;
      AtribuirValorOpcional(
        Consulta.ParamByName('IDI_BASE_CALCULO'), AItens[I].BaseCalculo);
      AtribuirValorOpcional(
        Consulta.ParamByName('IDI_QUANTIDADE'), DadosItem.Quantidade);
      Consulta.ParamByName('IDI_COMPETENCIA').AsString := ACompetencia;
      Consulta.ParamByName('USU_CODIGO').AsInteger := AUsuarioCodigo;
      Consulta.ExecSQL;

      for J := 0 to High(AItens[I].Lancamentos) do
      begin
        IdLancamento := ProximoRegistro('GEN_IBSCBS_IBL');
        Consulta.SQL.Text :=
          'INSERT INTO IBSCBS_LANCAMENTO (' +
          '  IBL_REGISTRO, IDI_REGISTRO, IBL_TRIBUTO, ' +
          '  IBL_COMPONENTE, IBL_NATUREZA, IBL_ORIGEM, ' +
          '  IBL_ALIQUOTA, IBL_PERC_DIFERIMENTO, ' +
          '  IBL_VALOR_DIFERIMENTO, IBL_VALOR_DEV_TRIBUTO, ' +
          '  IBL_PERC_REDUCAO_ALIQ, IBL_ALIQUOTA_EFETIVA, ' +
          '  IBL_VALOR_TRIBUTO, IBL_SITUACAO, USU_CODIGO) ' +
          'VALUES (' +
          '  :IBL_REGISTRO, :IDI_REGISTRO, :IBL_TRIBUTO, ' +
          '  ''RG'', ''D'', ''VEN'', ' +
          '  :IBL_ALIQUOTA, :IBL_PERC_DIFERIMENTO, ' +
          '  :IBL_VALOR_DIFERIMENTO, :IBL_VALOR_DEV_TRIBUTO, ' +
          '  :IBL_PERC_REDUCAO_ALIQ, :IBL_ALIQUOTA_EFETIVA, ' +
          '  :IBL_VALOR_TRIBUTO, ''P'', :USU_CODIGO)';
        Consulta.ParamByName('IBL_REGISTRO').AsInteger := IdLancamento;
        Consulta.ParamByName('IDI_REGISTRO').AsInteger := IdDocumentoItem;
        Consulta.ParamByName('IBL_TRIBUTO').AsString :=
          AItens[I].Lancamentos[J].Tributo;
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_ALIQUOTA'),
          AItens[I].Lancamentos[J].Aliquota);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_PERC_DIFERIMENTO'),
          AItens[I].Lancamentos[J].PercentualDiferimento);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_VALOR_DIFERIMENTO'),
          AItens[I].Lancamentos[J].ValorDiferimento);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_VALOR_DEV_TRIBUTO'),
          AItens[I].Lancamentos[J].ValorDevolvido);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_PERC_REDUCAO_ALIQ'),
          AItens[I].Lancamentos[J].PercentualReducao);
        AtribuirValorOpcional(
          Consulta.ParamByName('IBL_ALIQUOTA_EFETIVA'),
          AItens[I].Lancamentos[J].AliquotaEfetiva);
        Consulta.ParamByName('IBL_VALOR_TRIBUTO').AsFloat :=
          AItens[I].Lancamentos[J].ValorTributo;
        Consulta.ParamByName('USU_CODIGO').AsInteger := AUsuarioCodigo;
        Consulta.ExecSQL;

        Consulta.SQL.Text :=
          'INSERT INTO IBSCBS_LANCAMENTO_HISTORICO (' +
          '  IBH_REGISTRO, IBL_REGISTRO, IBH_SITUACAO_ANTERIOR, ' +
          '  IBH_SITUACAO_NOVA, IBH_ORIGEM, IBH_JUSTIFICATIVA, ' +
          '  USU_CODIGO) ' +
          'VALUES (' +
          '  :IBH_REGISTRO, :IBL_REGISTRO, NULL, ' +
          '  ''P'', ''D'', :IBH_JUSTIFICATIVA, :USU_CODIGO)';
        Consulta.ParamByName('IBH_REGISTRO').AsInteger :=
          ProximoRegistro('GEN_IBSCBS_IBH');
        Consulta.ParamByName('IBL_REGISTRO').AsInteger := IdLancamento;
        Consulta.ParamByName('IBH_JUSTIFICATIVA').AsString :=
          'Criação automática pela autorização da NF-e.';
        Consulta.ParamByName('USU_CODIGO').AsInteger := AUsuarioCodigo;
        Consulta.ExecSQL;
      end;
    end;
  finally
    Consulta.Free;
  end;
end;

class function TDebCredIbsCbs.ProximoRegistro(
  const ASequence: string): Integer;
var
  Consulta: TSQLQuery;
begin
  Consulta := CriarConsulta;
  try
    Consulta.SQL.Text :=
      'SELECT GEN_ID(' + ASequence + ', 1) AS REGISTRO ' +
      'FROM RDB$DATABASE';
    Consulta.Open;
    Result := Consulta.FieldByName('REGISTRO').AsInteger;
  finally
    Consulta.Free;
  end;
end;

end.
