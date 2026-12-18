unit uDebCredIbsCbs;

interface

uses
  Data.SqlExpr;

type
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

    class function CriarConsulta: TSQLQuery; static;
    class function CarregarDadosNota(const ANfRegistro: Integer;
      const AEmpresaCodigo: string): TDadosNota; static;
    class function CarregarItemNota(const ADadosNota: TDadosNota;
      const AEmpresaCodigo: string;
      const ANumeroItem: Integer): TDadosItemNota; static;
    class function CarregarXmlAutorizado(const ANfRegistro: Integer;
      const AEmpresaCodigo: string): string; static;
    class function InterpretarXml(const AXml: string;
      out AFinalidade: Integer; out ACompetencia,
      AChaveAcesso: string): TItensXml; static;
    class procedure BloquearNota(const ANfRegistro: Integer;
      const AEmpresaCodigo: string); static;
    class procedure ObterQuantidadesPersistidas(const ANfRegistro: Integer;
      const AEmpresaCodigo: string; out AItens, ALancamentos,
      AHistoricos: Integer); static;
    class procedure PersistirItens(const AItens: TItensXml;
      const ADadosNota: TDadosNota; const AEmpresaCodigo: string;
      const ACompetencia: string; const ANfRegistro,
      AUsuarioCodigo: Integer); static;
    class function ProximoRegistro(const ASequence: string): Integer; static;
  public
    class procedure Executar(const ANfRegistro: Integer);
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

class procedure TDebCredIbsCbs.Executar(const ANfRegistro: Integer);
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
