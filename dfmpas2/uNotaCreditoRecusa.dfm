inherited frmNotaCreditoRecusa: TfrmNotaCreditoRecusa
  Caption = 'Nota de Cr'#233'dito por recusa parcial'
  ClientHeight = 440
  ClientWidth = 820
  ExplicitWidth = 836
  ExplicitHeight = 479
  PixelsPerInch = 96
  TextHeight = 13
  object pnlNota: TPanel [0]
    Left = 0
    Top = 0
    Width = 820
    Height = 68
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object lblNota: TLabel
      Left = 16
      Top = 14
      Width = 3
      Height = 13
    end
    object lblOrientacao: TLabel
      Left = 16
      Top = 34
      Width = 790
      Height = 26
      AutoSize = False
      Caption =
        'Informe as quantidades recusadas na grade. Limite parcial: considera ' +
        'reservas e consumos vinculados, mas n'#227'o devolu'#231#245'es. N'#227'o '#233' saldo definitivo; os dados n'#227'o ser'#227'o gravados.'
      WordWrap = True
    end
  end
  object grdItens: TDBGrid [1]
    Left = 0
    Top = 68
    Width = 820
    Height = 320
    Align = alClient
    DataSource = dsItens
    Options = [dgEditing, dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgCancelOnExit]
    TabOrder = 1
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
    Columns = <
      item
        Expanded = False
        FieldName = 'IDI_NUMERO_ITEM'
        Title.Caption = 'Item'
        Width = 40
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'PRD_REFER'
        Title.Caption = 'Refer'#234'ncia'
        Width = 105
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'PRD_DESCRI'
        Title.Caption = 'Descri'#231#227'o'
        Width = 290
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'IDI_QUANTIDADE'
        Title.Caption = 'Quantidade original'
        Width = 105
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'LIMITE_PARCIAL'
        Title.Caption = 'Limite parcial'
        Width = 105
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'QTDE_RECUSADA'
        Title.Caption = 'Qtd. recusada'
        Width = 105
        Visible = True
      end>
  end
  object pnlRodape: TPanel [2]
    Left = 0
    Top = 388
    Width = 820
    Height = 52
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    DesignSize = (
      820
      52)
    object btnFechar: TButton
      Left = 728
      Top = 13
      Width = 75
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Fechar'
      TabOrder = 0
      OnClick = btnFecharClick
    end
  end
  inherited ACBrEnterTab1: TACBrEnterTab
    Left = 136
    Top = 240
  end
  inherited FDPhysFBDriverLink1: TFDPhysFBDriverLink
    Left = 336
    Top = 224
  end
  inherited FDGUIxWaitCursor1: TFDGUIxWaitCursor
    Left = 272
    Top = 224
  end
  object dsItens: TDataSource
    DataSet = memItens
    Left = 392
    Top = 112
  end
  object qItens: TFDQuery
    Connection = dbConn
    Left = 456
    Top = 112
  end
  object memItens: TFDMemTable
    Left = 520
    Top = 112
  end
end
