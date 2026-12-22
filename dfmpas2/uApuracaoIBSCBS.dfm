inherited frmApuracaoIBSCBS: TfrmApuracaoIBSCBS
  Caption = 'Apura'#231#227'o do IBS/CBS'
  ClientHeight = 681
  ClientWidth = 1264
  Constraints.MinHeight = 600
  Constraints.MinWidth = 1024
  KeyPreview = True
  Position = poMainFormCenter
  OnKeyDown = FormKeyDown
  OnResize = FormResize
  ExplicitWidth = 1280
  ExplicitHeight = 720
  PixelsPerInch = 96
  TextHeight = 13
  object pnlCabecalho: TPanel [0]
    Left = 0
    Top = 0
    Width = 1264
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    DesignSize = (
      1264
      50)
    object lblTitulo: TLabel
      Left = 16
      Top = 8
      Width = 208
      Height = 23
      Caption = 'Apura'#231#227'o do IBS/CBS'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -19
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblEmpresa: TLabel
      Left = 17
      Top = 32
      Width = 45
      Height = 13
      Caption = 'Empresa:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGrayText
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
    end
    object btnApropriar: TButton
      Left = 874
      Top = 12
      Width = 170
      Height = 27
      Anchors = [akTop, akRight]
      Caption = 'Apropriar selecionados'
      TabOrder = 0
      OnClick = btnApropriarClick
    end
    object btnAtualizar: TButton
      Left = 1052
      Top = 12
      Width = 92
      Height = 27
      Anchors = [akTop, akRight]
      Caption = 'Atualizar (F5)'
      TabOrder = 1
      OnClick = btnConsultarClick
    end
    object btnSair: TButton
      Left = 1153
      Top = 12
      Width = 92
      Height = 27
      Anchors = [akTop, akRight]
      Cancel = True
      Caption = 'Sair (Esc)'
      TabOrder = 2
      OnClick = btnSairClick
    end
  end
  object pnlFiltros: TPanel [1]
    Left = 0
    Top = 50
    Width = 1264
    Height = 88
    Align = alTop
    BevelOuter = bvNone
    BorderWidth = 8
    TabOrder = 1
    DesignSize = (
      1264
      88)
    object lblMes: TLabel
      Left = 12
      Top = 8
      Width = 19
      Height = 13
      Caption = 'M'#234's'
    end
    object lblAno: TLabel
      Left = 147
      Top = 8
      Width = 19
      Height = 13
      Caption = 'Ano'
    end
    object lblTributo: TLabel
      Left = 238
      Top = 8
      Width = 34
      Height = 13
      Caption = 'Tributo'
    end
    object lblNatureza: TLabel
      Left = 388
      Top = 8
      Width = 44
      Height = 13
      Caption = 'Natureza'
    end
    object lblSituacao: TLabel
      Left = 538
      Top = 8
      Width = 41
      Height = 13
      Caption = 'Situa'#231#227'o'
    end
    object lblOrigem: TLabel
      Left = 12
      Top = 48
      Width = 34
      Height = 13
      Caption = 'Origem'
    end
    object lblComponente: TLabel
      Left = 238
      Top = 48
      Width = 61
      Height = 13
      Caption = 'Componente'
    end
    object cbMes: TComboBox
      Left = 12
      Top = 23
      Width = 127
      Height = 21
      Style = csDropDownList
      TabOrder = 0
    end
    object cbAno: TComboBox
      Left = 147
      Top = 23
      Width = 83
      Height = 21
      Style = csDropDownList
      TabOrder = 1
    end
    object cbTributo: TComboBox
      Left = 238
      Top = 23
      Width = 142
      Height = 21
      Style = csDropDownList
      TabOrder = 2
    end
    object cbNatureza: TComboBox
      Left = 388
      Top = 23
      Width = 142
      Height = 21
      Style = csDropDownList
      TabOrder = 3
      OnChange = cbNaturezaChange
    end
    object cbSituacao: TComboBox
      Left = 538
      Top = 23
      Width = 196
      Height = 21
      Style = csDropDownList
      TabOrder = 4
    end
    object cbOrigem: TComboBox
      Left = 12
      Top = 63
      Width = 218
      Height = 21
      Style = csDropDownList
      TabOrder = 5
    end
    object cbComponente: TComboBox
      Left = 238
      Top = 63
      Width = 292
      Height = 21
      Style = csDropDownList
      TabOrder = 6
    end
    object btnConsultar: TButton
      Left = 1042
      Top = 50
      Width = 98
      Height = 29
      Anchors = [akTop, akRight]
      Caption = 'Consultar'
      Default = True
      TabOrder = 7
      OnClick = btnConsultarClick
    end
    object btnLimpar: TButton
      Left = 1147
      Top = 50
      Width = 98
      Height = 29
      Anchors = [akTop, akRight]
      Caption = 'Limpar filtros'
      TabOrder = 8
      OnClick = btnLimparClick
    end
  end
  object pnlResumo: TPanel [2]
    Left = 0
    Top = 138
    Width = 1264
    Height = 126
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 2
    object pnlIndicadores: TPanel
      Left = 0
      Top = 0
      Width = 632
      Height = 126
      Align = alLeft
      BevelOuter = bvNone
      TabOrder = 0
      object pnlDebitos: TPanel
        Left = 8
        Top = 8
        Width = 148
        Height = 104
        BevelKind = bkFlat
        BevelOuter = bvNone
        Color = 15461355
        ParentBackground = False
        TabOrder = 0
        object lblDebitosTitulo: TLabel
          Left = 12
          Top = 15
          Width = 43
          Height = 13
          Caption = 'D'#233'bitos'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblDebitosValor: TLabel
          Left = 12
          Top = 47
          Width = 62
          Height = 19
          Caption = 'R$ 0,00'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 33023
          Font.Height = -16
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object pnlCreditos: TPanel
        Left = 164
        Top = 8
        Width = 148
        Height = 104
        BevelKind = bkFlat
        BevelOuter = bvNone
        Color = 15007715
        ParentBackground = False
        TabOrder = 1
        object lblCreditosTitulo: TLabel
          Left = 12
          Top = 15
          Width = 47
          Height = 13
          Caption = 'Cr'#233'ditos'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblCreditosValor: TLabel
          Left = 12
          Top = 47
          Width = 62
          Height = 19
          Caption = 'R$ 0,00'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clGreen
          Font.Height = -16
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object pnlSaldo: TPanel
        Left = 320
        Top = 8
        Width = 148
        Height = 104
        BevelKind = bkFlat
        BevelOuter = bvNone
        Color = 15790320
        ParentBackground = False
        TabOrder = 2
        object lblSaldoTitulo: TLabel
          Left = 12
          Top = 15
          Width = 71
          Height = 13
          Caption = 'Saldo l'#237'quido'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblSaldoValor: TLabel
          Left = 12
          Top = 47
          Width = 62
          Height = 19
          Caption = 'R$ 0,00'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -16
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object pnlRegistros: TPanel
        Left = 476
        Top = 8
        Width = 148
        Height = 104
        BevelKind = bkFlat
        BevelOuter = bvNone
        Color = 15790320
        ParentBackground = False
        TabOrder = 3
        object lblRegistrosTitulo: TLabel
          Left = 12
          Top = 15
          Width = 76
          Height = 13
          Caption = 'Lan'#231'amentos'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblRegistrosValor: TLabel
          Left = 12
          Top = 44
          Width = 13
          Height = 25
          Caption = '0'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
    end
    object pnlMatriz: TPanel
      Left = 632
      Top = 0
      Width = 632
      Height = 126
      Align = alClient
      BevelOuter = bvNone
      BorderWidth = 8
      TabOrder = 1
      object lblMatrizTitulo: TLabel
        Left = 8
        Top = 8
        Width = 126
        Height = 16
        Align = alTop
        Caption = 'Resumo por tributo'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object sgResumo: TStringGrid
        Left = 8
        Top = 24
        Width = 616
        Height = 94
        Align = alClient
        ColCount = 6
        DefaultColWidth = 95
        DefaultRowHeight = 20
        RowCount = 4
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine]
        TabOrder = 0
      end
    end
  end
  object pnlConteudo: TPanel [3]
    Left = 0
    Top = 264
    Width = 1264
    Height = 417
    Align = alClient
    BevelOuter = bvNone
    BorderWidth = 8
    TabOrder = 3
    object lblLancamentos: TLabel
      Left = 8
      Top = 8
      Width = 1248
      Height = 19
      Align = alTop
      Caption = 'Lan'#231'amentos'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
      ExplicitWidth = 107
    end
    object grdLancamentos: TcxGrid
      Left = 8
      Top = 27
      Width = 1248
      Height = 174
      Align = alClient
      TabOrder = 0
      LookAndFeel.Kind = lfFlat
      LookAndFeel.NativeStyle = False
      object tvLancamentos: TcxGridDBTableView
        Navigator.Buttons.CustomButtons = <>
        DataController.DataSource = dsLancamentos
        DataController.Summary.DefaultGroupSummaryItems = <>
        DataController.Summary.FooterSummaryItems = <
          item
            Format = 'Total: #,##0.00000'
            Kind = skSum
            FieldName = 'IBL_VALOR_TRIBUTO'
            Column = colValorTributo
          end>
        DataController.Summary.SummaryGroups = <>
        OptionsData.CancelOnExit = False
        OptionsData.Deleting = False
        OptionsData.DeletingConfirmation = False
        OptionsData.Editing = False
        OptionsData.Inserting = False
        OptionsSelection.MultiSelect = True
        OptionsView.Footer = True
        OptionsView.GroupByBox = False
        object colRegistro: TcxGridDBColumn
          DataBinding.FieldName = 'IBL_REGISTRO'
          Visible = False
          Options.Editing = False
          VisibleForCustomization = False
        end
        object colCompetencia: TcxGridDBColumn
          Caption = 'Compet'#234'ncia'
          DataBinding.FieldName = 'IDI_COMPETENCIA'
          Options.Editing = False
          Width = 76
        end
        object colDataDocumento: TcxGridDBColumn
          Caption = 'Data'
          DataBinding.FieldName = 'IDI_DATA_DOCUMENTO'
          Options.Editing = False
          Width = 76
        end
        object colFonte: TcxGridDBColumn
          Caption = 'Fonte'
          DataBinding.FieldName = 'TIPO_FONTE_DESC'
          Options.Editing = False
          Width = 70
        end
        object colDocumento: TcxGridDBColumn
          Caption = 'Documento'
          DataBinding.FieldName = 'DOCUMENTO'
          Options.Editing = False
          Width = 84
        end
        object colParticipante: TcxGridDBColumn
          Caption = 'Participante'
          DataBinding.FieldName = 'PARTICIPANTE'
          Options.Editing = False
          Width = 220
        end
        object colItem: TcxGridDBColumn
          Caption = 'Item'
          DataBinding.FieldName = 'IDI_NUMERO_ITEM'
          HeaderAlignmentHorz = taCenter
          Options.Editing = False
          Width = 45
        end
        object colTributo: TcxGridDBColumn
          Caption = 'Tributo'
          DataBinding.FieldName = 'TRIBUTO_DESC'
          Options.Editing = False
          Width = 91
        end
        object colComponente: TcxGridDBColumn
          Caption = 'Componente'
          DataBinding.FieldName = 'COMPONENTE_DESC'
          Options.Editing = False
          Width = 105
        end
        object colNatureza: TcxGridDBColumn
          Caption = 'Natureza'
          DataBinding.FieldName = 'NATUREZA_DESC'
          Options.Editing = False
          Width = 70
        end
        object colOrigem: TcxGridDBColumn
          Caption = 'Origem'
          DataBinding.FieldName = 'ORIGEM_DESC'
          Options.Editing = False
          Width = 85
        end
        object colSituacao: TcxGridDBColumn
          Caption = 'Situa'#231#227'o'
          DataBinding.FieldName = 'SITUACAO_DESC'
          Options.Editing = False
          Width = 86
        end
        object colBaseCalculo: TcxGridDBColumn
          Caption = 'Base'
          DataBinding.FieldName = 'BASE_CALCULO'
          HeaderAlignmentHorz = taRightJustify
          Options.Editing = False
          Width = 91
        end
        object colAliquota: TcxGridDBColumn
          Caption = 'Al'#237'quota'
          DataBinding.FieldName = 'IBL_ALIQUOTA'
          HeaderAlignmentHorz = taRightJustify
          Options.Editing = False
          Width = 78
        end
        object colValorTributo: TcxGridDBColumn
          Caption = 'Valor'
          DataBinding.FieldName = 'IBL_VALOR_TRIBUTO'
          HeaderAlignmentHorz = taRightJustify
          Options.Editing = False
          Width = 95
        end
      end
      object lvLancamentos: TcxGridLevel
        GridView = tvLancamentos
      end
    end
    object pgcDetalhes: TPageControl
      Left = 8
      Top = 201
      Width = 1248
      Height = 208
      ActivePage = tsDetalhes
      Align = alBottom
      TabOrder = 1
      object tsDetalhes: TTabSheet
        Caption = 'Detalhes fiscais'
        ExplicitLeft = 0
        ExplicitTop = 0
        ExplicitWidth = 0
        ExplicitHeight = 0
        object gbDocumento: TGroupBox
          Left = 0
          Top = 0
          Width = 615
          Height = 180
          Align = alLeft
          Caption = ' Documento '
          TabOrder = 0
          object lblDetCompetencia: TLabel
            Left = 12
            Top = 23
            Width = 62
            Height = 13
            Caption = 'Compet'#234'ncia'
          end
          object lblDetFonte: TLabel
            Left = 126
            Top = 23
            Width = 28
            Height = 13
            Caption = 'Fonte'
          end
          object lblDetDocumento: TLabel
            Left = 258
            Top = 23
            Width = 54
            Height = 13
            Caption = 'Documento'
          end
          object lblDetItem: TLabel
            Left = 422
            Top = 23
            Width = 22
            Height = 13
            Caption = 'Item'
          end
          object lblDetParticipante: TLabel
            Left = 12
            Top = 70
            Width = 57
            Height = 13
            Caption = 'Participante'
          end
          object lblDetChave: TLabel
            Left = 12
            Top = 117
            Width = 82
            Height = 13
            Caption = 'Chave de acesso'
          end
          object edtCompetencia: TDBEdit
            Left = 12
            Top = 38
            Width = 106
            Height = 21
            Color = clBtnFace
            DataField = 'IDI_COMPETENCIA'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 0
          end
          object edtFonte: TDBEdit
            Left = 126
            Top = 38
            Width = 124
            Height = 21
            Color = clBtnFace
            DataField = 'TIPO_FONTE_DESC'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 1
          end
          object edtDocumento: TDBEdit
            Left = 258
            Top = 38
            Width = 156
            Height = 21
            Color = clBtnFace
            DataField = 'DOCUMENTO'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 2
          end
          object edtItem: TDBEdit
            Left = 422
            Top = 38
            Width = 70
            Height = 21
            Color = clBtnFace
            DataField = 'IDI_NUMERO_ITEM'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 3
          end
          object edtParticipante: TDBEdit
            Left = 12
            Top = 85
            Width = 480
            Height = 21
            Color = clBtnFace
            DataField = 'PARTICIPANTE'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 4
          end
          object edtChave: TDBEdit
            Left = 12
            Top = 132
            Width = 480
            Height = 21
            Color = clBtnFace
            DataField = 'IDI_CHAVE_ACESSO'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 5
          end
        end
        object gbFiscal: TGroupBox
          Left = 615
          Top = 0
          Width = 625
          Height = 180
          Align = alClient
          Caption = ' Lan'#231'amento fiscal '
          TabOrder = 1
          object lblDetCst: TLabel
            Left = 12
            Top = 23
            Width = 19
            Height = 13
            Caption = 'CST'
          end
          object lblDetClassificacao: TLabel
            Left = 83
            Top = 23
            Width = 108
            Height = 13
            Caption = 'Classifica'#231#227'o tribut'#225'ria'
          end
          object lblDetBase: TLabel
            Left = 229
            Top = 23
            Width = 23
            Height = 13
            Caption = 'Base'
          end
          object lblDetAliquota: TLabel
            Left = 348
            Top = 23
            Width = 39
            Height = 13
            Caption = 'Al'#237'quota'
          end
          object lblDetValor: TLabel
            Left = 467
            Top = 23
            Width = 24
            Height = 13
            Caption = 'Valor'
          end
          object lblDetNatureza: TLabel
            Left = 12
            Top = 70
            Width = 44
            Height = 13
            Caption = 'Natureza'
          end
          object lblDetSituacao: TLabel
            Left = 170
            Top = 70
            Width = 41
            Height = 13
            Caption = 'Situa'#231#227'o'
          end
          object lblDetComponente: TLabel
            Left = 328
            Top = 70
            Width = 61
            Height = 13
            Caption = 'Componente'
          end
          object edtCst: TDBEdit
            Left = 12
            Top = 38
            Width = 63
            Height = 21
            Color = clBtnFace
            DataField = 'IDI_CST'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 0
          end
          object edtClassificacao: TDBEdit
            Left = 83
            Top = 38
            Width = 138
            Height = 21
            Color = clBtnFace
            DataField = 'IDI_CCLASSTRIB'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 1
          end
          object edtBase: TDBEdit
            Left = 229
            Top = 38
            Width = 111
            Height = 21
            Color = clBtnFace
            DataField = 'BASE_CALCULO'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 2
          end
          object edtAliquota: TDBEdit
            Left = 348
            Top = 38
            Width = 111
            Height = 21
            Color = clBtnFace
            DataField = 'IBL_ALIQUOTA'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 3
          end
          object edtValor: TDBEdit
            Left = 467
            Top = 38
            Width = 111
            Height = 21
            Color = clBtnFace
            DataField = 'IBL_VALOR_TRIBUTO'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 4
          end
          object edtNatureza: TDBEdit
            Left = 12
            Top = 85
            Width = 150
            Height = 21
            Color = clBtnFace
            DataField = 'NATUREZA_DESC'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 5
          end
          object edtSituacao: TDBEdit
            Left = 170
            Top = 85
            Width = 150
            Height = 21
            Color = clBtnFace
            DataField = 'SITUACAO_DESC'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 6
          end
          object edtComponente: TDBEdit
            Left = 328
            Top = 85
            Width = 250
            Height = 21
            Color = clBtnFace
            DataField = 'COMPONENTE_DESC'
            DataSource = dsLancamentos
            ReadOnly = True
            TabOrder = 7
          end
        end
      end
      object tsHistorico: TTabSheet
        Caption = 'Hist'#243'rico'
        ImageIndex = 1
        ExplicitLeft = 0
        ExplicitTop = 0
        ExplicitWidth = 0
        ExplicitHeight = 0
        object grdHistorico: TcxGrid
          Left = 0
          Top = 0
          Width = 1240
          Height = 180
          Align = alClient
          TabOrder = 0
          LookAndFeel.Kind = lfFlat
          LookAndFeel.NativeStyle = False
          object tvHistorico: TcxGridDBTableView
            Navigator.Buttons.CustomButtons = <>
            DataController.DataSource = dsHistorico
            DataController.Summary.DefaultGroupSummaryItems = <>
            DataController.Summary.FooterSummaryItems = <>
            DataController.Summary.SummaryGroups = <>
            OptionsData.Deleting = False
            OptionsData.DeletingConfirmation = False
            OptionsData.Editing = False
            OptionsData.Inserting = False
            OptionsView.GroupByBox = False
            object colHistData: TcxGridDBColumn
              Caption = 'Data e hora'
              DataBinding.FieldName = 'IBH_DATA_ALTERACAO'
              Options.Editing = False
              Width = 140
            end
            object colHistSituacaoAnterior: TcxGridDBColumn
              Caption = 'Situa'#231#227'o anterior'
              DataBinding.FieldName = 'IBH_SITUACAO_ANTERIOR'
              Options.Editing = False
              Width = 110
            end
            object colHistSituacaoNova: TcxGridDBColumn
              Caption = 'Situa'#231#227'o nova'
              DataBinding.FieldName = 'IBH_SITUACAO_NOVA'
              Options.Editing = False
              Width = 110
            end
            object colHistOrigem: TcxGridDBColumn
              Caption = 'Origem'
              DataBinding.FieldName = 'ORIGEM_DESC'
              Options.Editing = False
              Width = 130
            end
            object colHistJustificativa: TcxGridDBColumn
              Caption = 'Justificativa'
              DataBinding.FieldName = 'IBH_JUSTIFICATIVA'
              Options.Editing = False
              Width = 600
            end
            object colHistUsuario: TcxGridDBColumn
              Caption = 'Usu'#225'rio'
              DataBinding.FieldName = 'USU_CODIGO'
              Options.Editing = False
              Width = 80
            end
          end
          object lvHistorico: TcxGridLevel
            GridView = tvHistorico
          end
        end
      end
    end
  end
  object qResumo: TFDQuery
    Connection = dbConn
    Left = 808
    Top = 96
  end
  object qLancamentos: TFDQuery
    AfterScroll = qLancamentosAfterScroll
    Connection = dbConn
    Left = 880
    Top = 96
  end
  object qHistorico: TFDQuery
    Connection = dbConn
    Left = 952
    Top = 96
  end
  object dsLancamentos: TDataSource
    DataSet = qLancamentos
    Left = 880
    Top = 152
  end
  object dsHistorico: TDataSource
    DataSet = qHistorico
    Left = 952
    Top = 152
  end
end
