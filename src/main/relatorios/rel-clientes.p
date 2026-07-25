DEFINE VARIABLE lTxt       AS LOGICAL NO-UNDO INIT TRUE.
DEFINE VARIABLE lXls       AS LOGICAL NO-UNDO INIT FALSE.
DEFINE VARIABLE lDoc       AS LOGICAL NO-UNDO INIT FALSE.
DEFINE VARIABLE lCancelado AS LOGICAL NO-UNDO INIT FALSE.

DEFINE BUTTON bt-ok      LABEL "OK"       AUTO-GO.
DEFINE BUTTON bt-cancela LABEL "Cancelar" AUTO-ENDKEY.

DEFINE FRAME f-formato
    SKIP(1)
    "Escolha o(s) formato(s) de exportacao:" SKIP(1)
    lTxt LABEL "Texto (.txt)"  VIEW-AS TOGGLE-BOX SKIP
    lXls LABEL "Excel (.xlsx)" VIEW-AS TOGGLE-BOX SKIP
    lDoc LABEL "Word (.docx)"  VIEW-AS TOGGLE-BOX
    SKIP(1)
    bt-ok SPACE(3) bt-cancela SKIP(1)
    WITH VIEW-AS DIALOG-BOX TITLE "Formato de Exportacao - Clientes" CENTERED SIDE-LABELS.

ON 'choose' OF bt-cancela IN FRAME f-formato DO:
    ASSIGN lCancelado = TRUE.
END.

UPDATE lTxt lXls lDoc bt-ok bt-cancela WITH FRAME f-formato.

IF lCancelado THEN RETURN.

IF NOT (lTxt OR lXls OR lDoc) THEN DO:
    MESSAGE "Selecione ao menos um formato de exportacao." VIEW-AS ALERT-BOX WARNING.
    RETURN.
END.

IF lTxt THEN RUN piExportarTxt.
IF lXls THEN RUN piExportarExcel.
IF lDoc THEN RUN piExportarWord.

RETURN.

/* ============================================================ */
/* TXT - relatorio em texto plano (formato original)             */
/* ============================================================ */
PROCEDURE piExportarTxt:
    DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.

    DEFINE FRAME f-cab HEADER
        SPACE(35) "Relatorio de Clientes" SKIP(1)
        "Codigo Nome" SPACE(8) "Endereco" SPACE(20) "Cidade" SPACE(8) "Observacao" SKIP
        "------- ----------- ------------------------- ----------- -----------" SKIP
        WITH PAGE-TOP WIDTH 120 NO-BOX STREAM-IO.

    DEFINE FRAME f-dados
        Clientes.CodCliente  COLUMN-LABEL "" FORMAT ">>>>9" SPACE(1)
        Clientes.NomCliente  COLUMN-LABEL "" FORMAT "x(10)" SPACE(1)
        Clientes.CodEndereco COLUMN-LABEL "" FORMAT "x(25)" SPACE(1)
        Cidades.NomCidade    COLUMN-LABEL "" FORMAT "x(10)" SPACE(1)
        Clientes.Observacao  COLUMN-LABEL "" FORMAT "x(20)"
        WITH DOWN WIDTH 120 NO-LABELS.

    ASSIGN cArq = "c:\dados\rel-clientes.txt".

    OUTPUT TO VALUE(cArq) PAGE-SIZE 60 PAGED.
    VIEW FRAME f-cab.
    FOR EACH Clientes NO-LOCK,
        FIRST Cidades WHERE Cidades.CodCidade = Clientes.CodCidade NO-LOCK
        BY Clientes.NomCliente:
        DISPLAY
            Clientes.CodCliente
            Clientes.NomCliente
            Clientes.CodEndereco
            Cidades.NomCidade
            Clientes.Observacao
            WITH FRAME f-dados.
    END.
    OUTPUT CLOSE.

    OS-COMMAND NO-WAIT VALUE("notepad.exe " + cArq).
    MESSAGE "Relatorio gerado em:" SKIP cArq VIEW-AS ALERT-BOX INFORMATION.
END PROCEDURE.

/* ============================================================ */
/* EXCEL - relatorio em planilha .xlsx via OLE Automation         */
/* ============================================================ */
PROCEDURE piExportarExcel:
    DEFINE VARIABLE chExcelApp  AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chWorkbook  AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chWorksheet AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE iLinha      AS INTEGER    NO-UNDO.
    DEFINE VARIABLE cArq        AS CHARACTER  NO-UNDO.

    ASSIGN cArq = "c:\dados\rel-clientes.xlsx".

    CREATE "Excel.Application" chExcelApp NO-ERROR.
    IF NOT VALID-HANDLE(chExcelApp) THEN DO:
        MESSAGE "Nao foi possivel abrir o Excel. Verifique se o Microsoft Excel esta instalado."
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    chExcelApp:VISIBLE = FALSE.
    chExcelApp:DisplayAlerts = FALSE. 
    chWorkbook  = chExcelApp:Workbooks:ADD().
    chWorksheet = chWorkbook:Worksheets:ITEM(1).
    chWorksheet:NAME = "Clientes".

    ASSIGN
        chWorksheet:Cells(1,1):VALUE = "Codigo"
        chWorksheet:Cells(1,2):VALUE = "Nome"
        chWorksheet:Cells(1,3):VALUE = "Endereco"
        chWorksheet:Cells(1,4):VALUE = "Cidade"
        chWorksheet:Cells(1,5):VALUE = "UF"
        chWorksheet:Cells(1,6):VALUE = "Observacao".

    chWorksheet:Range("A1:F1"):Font:Bold = TRUE.
    chWorksheet:Range("A1:F1"):Interior:ColorIndex = 15.

    iLinha = 2.
    FOR EACH Clientes NO-LOCK,
        FIRST Cidades WHERE Cidades.CodCidade = Clientes.CodCidade NO-LOCK
        BY Clientes.NomCliente:

        ASSIGN
            chWorksheet:Cells(iLinha,1):VALUE = Clientes.CodCliente
            chWorksheet:Cells(iLinha,2):VALUE = Clientes.NomCliente
            chWorksheet:Cells(iLinha,3):VALUE = Clientes.CodEndereco
            chWorksheet:Cells(iLinha,4):VALUE = Cidades.NomCidade
            chWorksheet:Cells(iLinha,5):VALUE = Cidades.CodUF
            chWorksheet:Cells(iLinha,6):VALUE = Clientes.Observacao.

        iLinha = iLinha + 1.
    END.

    chWorksheet:Columns("A:F"):AutoFit().

    chWorkbook:SaveAs(cArq, 51, "", "", FALSE, FALSE, 1).
    chExcelApp:QUIT().

    RELEASE OBJECT chWorksheet.
    RELEASE OBJECT chWorkbook.
    RELEASE OBJECT chExcelApp.

    OS-COMMAND NO-WAIT VALUE(cArq).
    MESSAGE "Relatorio gerado em:" SKIP cArq VIEW-AS ALERT-BOX INFORMATION.
END PROCEDURE.

/* ============================================================ */
/* WORD - relatorio em documento .docx via OLE Automation         */
/* ============================================================ */
PROCEDURE piExportarWord:
    DEFINE VARIABLE chWordApp AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chDoc     AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chSel     AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chTable   AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE iLinha    AS INTEGER    NO-UNDO.
    DEFINE VARIABLE iTotal    AS INTEGER    NO-UNDO.
    DEFINE VARIABLE cArq      AS CHARACTER  NO-UNDO.

    ASSIGN cArq = "c:\dados\rel-clientes.docx".

    iTotal = 0.
    FOR EACH Clientes NO-LOCK:
        iTotal = iTotal + 1.
    END.

    IF iTotal = 0 THEN DO:
        MESSAGE "Nao ha clientes cadastrados para exportar." VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.

    CREATE "Word.Application" chWordApp NO-ERROR.
    IF NOT VALID-HANDLE(chWordApp) THEN DO:
        MESSAGE "Nao foi possivel abrir o Word. Verifique se o Microsoft Word esta instalado."
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    chWordApp:VISIBLE = FALSE.
    chWordApp:DisplayAlerts = 0. 
    chDoc = chWordApp:Documents:ADD().
    chSel = chWordApp:Selection.

    chSel:Font:Size = 16.
    chSel:Font:Bold = TRUE.
    chSel:TypeText("Relatorio de Clientes").
    chSel:TypeParagraph().
    chSel:Font:Size = 11.
    chSel:Font:Bold = FALSE.
    chSel:TypeParagraph().

    chTable = chDoc:Tables:Add(chSel:RANGE, iTotal + 1, 5).
    chTable:Borders:ENABLE = TRUE.

    ASSIGN
        chTable:Cell(1,1):RANGE:TEXT = "Codigo"
        chTable:Cell(1,2):RANGE:TEXT = "Nome"
        chTable:Cell(1,3):RANGE:TEXT = "Endereco"
        chTable:Cell(1,4):RANGE:TEXT = "Cidade"
        chTable:Cell(1,5):RANGE:TEXT = "Observacao".

    chTable:Rows:ITEM(1):RANGE:Font:Bold = TRUE.

    iLinha = 2.
    FOR EACH Clientes NO-LOCK,
        FIRST Cidades WHERE Cidades.CodCidade = Clientes.CodCidade NO-LOCK
        BY Clientes.NomCliente:

        ASSIGN
            chTable:Cell(iLinha,1):RANGE:TEXT = STRING(Clientes.CodCliente)
            chTable:Cell(iLinha,2):RANGE:TEXT = Clientes.NomCliente
            chTable:Cell(iLinha,3):RANGE:TEXT = Clientes.CodEndereco
            chTable:Cell(iLinha,4):RANGE:TEXT = Cidades.NomCidade
            chTable:Cell(iLinha,5):RANGE:TEXT = Clientes.Observacao.

        iLinha = iLinha + 1.
    END.

    chDoc:SaveAs(cArq, 16, FALSE, "", TRUE, "", FALSE).
    chWordApp:QUIT().

    RELEASE OBJECT chTable.
    RELEASE OBJECT chSel.
    RELEASE OBJECT chDoc.
    RELEASE OBJECT chWordApp.

    OS-COMMAND NO-WAIT VALUE(cArq).
    MESSAGE "Relatorio gerado em:" SKIP cArq VIEW-AS ALERT-BOX INFORMATION.
END PROCEDURE.

