inherited frmPendenciaIbsCbs: TfrmPendenciaIbsCbs
  Caption = 'Pendencias IBS/CBS'
  ClientHeight = 686
  ClientWidth = 1050
  Constraints.MinHeight = 686
  Constraints.MinWidth = 1000
  OnShow = AoMostrar
  PixelsPerInch = 96
  TextHeight = 13
  object pnlOrientacao: TPanel [0]
    Left = 0
    Top = 0
    Width = 1050
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object lblOrientacao: TLabel
      Left = 16
      Top = 10
      Width = 1018
      Height = 30
      AutoSize = False
      Caption =
        'Consulta de entradas pendentes, inclusive notas normais. Os dados ' +
        'nao sao alterados e esta tela nao bloqueia a emissao de credito.'
      WordWrap = True
    end
  end
  object grdPendencias: TDBGrid [1]
    Left = 0
    Top = 50
    Width = 1050
    Height = 163
    Align = alClient
    DataSource = dsPendencias
    ReadOnly = True
    TabOrder = 1
    Columns = <
      item
        Expanded = False
        FieldName = 'ENF_REGISTRO'
        Title.Caption = 'Registro'
        Width = 60
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'EMP_CODIGO'
        Title.Caption = 'Empresa'
        Width = 52
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'ENF_NOTANUMBER'
        Title.Caption = 'Nota'
        Width = 85
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'FOR_CODIGO'
        Title.Caption = 'Fornecedor'
        Width = 70
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'ENF_ENTRADA'
        Title.Caption = 'Entrada'
        Width = 80
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'ENF_CANCELADA'
        Title.Caption = 'Cancelada'
        Width = 65
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'IEC_SITUACAO'
        Title.Caption = 'Situacao'
        Width = 55
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'IEC_DETALHE'
        Title.Caption = 'Detalhe'
        Width = 300
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'ALERTA'
        Title.Caption = 'Alerta'
        Width = 150
        Visible = True
      end>
  end
  object pnlReferencias: TPanel [2]
    Left = 0
    Top = 213
    Width = 1050
    Height = 180
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object lblReferencias: TLabel
      Left = 0
      Top = 0
      Width = 1050
      Height = 20
      Align = alTop
      AutoSize = False
      Caption = 'Referencias do XML (consulta; nenhum vinculo e criado)'
    end
    object grdReferencias: TDBGrid
      Left = 0
      Top = 20
      Width = 1050
      Height = 160
      Align = alClient
      DataSource = dsReferencias
      ReadOnly = True
      TabOrder = 0
      Columns = <
        item
          Expanded = False
          FieldName = 'ITEM_ENTRADA'
          Title.Caption = 'Item da entrada'
          Width = 95
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'TIPO_REFERENCIA'
          Title.Caption = 'Origem da referencia'
          Width = 155
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'CHAVE_REFERENCIADA'
          Title.Caption = 'Chave referenciada'
          Width = 315
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'ITEM_ORIGINAL'
          Title.Caption = 'Item original informado'
          Width = 130
          Visible = True
        end>
    end
  end
  object pnlVendas: TPanel [3]
    Left = 0
    Top = 393
    Width = 1050
    Height = 165
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 3
    object lblVendas: TLabel
      Left = 0
      Top = 0
      Width = 1050
      Height = 20
      Align = alTop
      AutoSize = False
      Caption = 'Selecione uma referencia com chave e clique em Localizar venda.'
    end
    object grdVendas: TDBGrid
      Left = 0
      Top = 20
      Width = 1050
      Height = 145
      Align = alClient
      DataSource = dsVendas
      ReadOnly = True
      TabOrder = 0
      Columns = <
        item
          Expanded = False
          FieldName = 'NF_REGISTRO'
          Title.Caption = 'Registro'
          Width = 55
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'NF_NUM_NFE'
          Title.Caption = 'NF-e'
          Width = 65
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'NF_STATUS_NFE'
          Title.Caption = 'Status'
          Width = 45
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'NF_CANCELADA'
          Title.Caption = 'Cancelada'
          Width = 65
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'NF_ENTR_SAID'
          Title.Caption = 'Entrada/Saida'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'IDI_NUMERO_ITEM'
          Title.Caption = 'Item'
          Width = 45
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'PRD_REFER'
          Title.Caption = 'Referencia'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'PRD_DESCRI'
          Title.Caption = 'Descricao'
          Width = 240
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'IDI_QUANTIDADE'
          Title.Caption = 'Qtd. original'
          Width = 90
          Visible = True
        end>
    end
  end
  object pnlQuantidade: TPanel [4]
    Left = 0
    Top = 558
    Width = 1050
    Height = 46
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 4
    object lblQuantidade: TLabel
      Left = 12
      Top = 16
      Width = 200
      Height = 13
      AutoSize = False
      Caption = 'Qtd. adicional (unidades iguais):'
    end
    object edQuantidade: TEdit
      Left = 212
      Top = 12
      Width = 100
      Height = 21
      TabOrder = 0
      OnChange = edQuantidadeChange
    end
    object btnValidarQuantidade: TButton
      Left = 322
      Top = 10
      Width = 145
      Height = 25
      Caption = 'Validar quantidade'
      TabOrder = 1
      OnClick = btnValidarQuantidadeClick
    end
    object lblValidacao: TLabel
      Left = 478
      Top = 6
      Width = 560
      Height = 34
      AutoSize = False
      Caption =
        'Validacao parcial; nao verifica pendencias, saldo da entrada ou ' +
        'concorrencia.'
      WordWrap = True
    end
  end
  object pnlSelecao: TPanel [5]
    Left = 0
    Top = 604
    Width = 1050
    Height = 30
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 5
    object lblSelecao: TLabel
      Left = 0
      Top = 0
      Width = 1050
      Height = 30
      Align = alClient
      AutoSize = False
      Caption = 'Selecao temporaria: nenhum item devolvido selecionado.'
      Layout = tlCenter
    end
  end
  object pnlRodape: TPanel [6]
    Left = 0
    Top = 634
    Width = 1050
    Height = 52
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 6
    DesignSize = (
      1050
      52)
    object btnLerEntrada: TButton
      Left = 16
      Top = 13
      Width = 145
      Height = 25
      Caption = 'Ler XML da entrada'
      TabOrder = 0
      OnClick = btnLerEntradaClick
    end
    object btnLerArquivo: TButton
      Left = 170
      Top = 13
      Width = 145
      Height = 25
      Caption = 'Ler XML de arquivo'
      TabOrder = 1
      OnClick = btnLerArquivoClick
    end
    object btnSelecionarEntrada: TButton
      Left = 324
      Top = 13
      Width = 140
      Height = 25
      Caption = 'Selecionar devolvido'
      TabOrder = 2
      OnClick = btnSelecionarEntradaClick
    end
    object btnLocalizarVenda: TButton
      Left = 473
      Top = 13
      Width = 145
      Height = 25
      Caption = 'Localizar venda'
      TabOrder = 3
      OnClick = btnLocalizarVendaClick
    end
    object btnSelecionarOriginal: TButton
      Left = 627
      Top = 13
      Width = 155
      Height = 25
      Caption = 'Selecionar original'
      TabOrder = 4
      OnClick = btnSelecionarOriginalClick
    end
    object btnAtualizar: TButton
      Left = 868
      Top = 13
      Width = 80
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Atualizar'
      TabOrder = 5
      OnClick = btnAtualizarClick
    end
    object btnFechar: TButton
      Left = 960
      Top = 13
      Width = 75
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Fechar'
      TabOrder = 6
      OnClick = btnFecharClick
    end
  end
  object dsPendencias: TDataSource
    DataSet = qPendencias
    Left = 424
    Top = 112
  end
  object qPendencias: TFDQuery
    Connection = dbConn
    AfterScroll = qPendenciasAfterScroll
    Left = 480
    Top = 112
  end
  object dsReferencias: TDataSource
    DataSet = memReferencias
    Left = 536
    Top = 112
  end
  object memReferencias: TFDMemTable
    AfterScroll = memReferenciasAfterScroll
    Left = 592
    Top = 112
  end
  object dsVendas: TDataSource
    DataSet = qVendas
    Left = 704
    Top = 112
  end
  object qVendas: TFDQuery
    Connection = dbConn
    AfterScroll = qVendasAfterScroll
    Left = 760
    Top = 112
  end
  object dlgXml: TOpenDialog
    Filter = 'Arquivos XML (*.xml)|*.xml'
    Options = [ofFileMustExist, ofEnableSizing]
    Left = 648
    Top = 112
  end
end
