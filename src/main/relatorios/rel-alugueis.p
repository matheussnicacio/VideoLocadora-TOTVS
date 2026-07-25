DEFINE VARIABLE lTxt       AS LOGICAL NO-UNDO INIT TRUE.
DEFINE VARIABLE lXls       AS LOGICAL NO-UNDO INIT FALSE.
DEFINE VARIABLE lDoc       AS LOGICAL NO-UNDO INIT FALSE.
DEFINE VARIABLE lCancelado AS LOGICAL NO-UNDO INIT FALSE.

DEFINE BUTTON bt-ok       LABEL "OK"       AUTO-GO.
DEFINE BUTTON bt-cancela  LABEL "Cancelar" AUTO-ENDKEY.

DEFINE FRAME f-formato
    SKIP(1)
    "Escolha o(s) formato(s) de exportacao:" SKIP(1)
    lTxt LABEL "Texto (.txt)"  VIEW-AS TOGGLE-BOX SKIP
    lXls LABEL "Excel (.xlsx)" VIEW-AS TOGGLE-BOX SKIP
    lDoc LABEL "Word (.docx)"  VIEW-AS TOGGLE-BOX
    SKIP(1)
    bt-ok SPACE(3) bt-cancela SKIP(1)
    WITH VIEW-AS DIALOG-BOX TITLE "Formato de Exportacao - Alugueis" CENTERED SIDE-LABELS.

ON 'choose' OF bt-cancela IN FRAME f-formato DO:
    ASSIGN lCancelado = TRUE.
END.

/* Inclui os botoes na lista para que fiquem habilitados junto com os toggle-box */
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
    DEFINE VARIABLE cArq          AS CHARACTER NO-UNDO.
    DEFINE VARIABLE dTotalAluguel AS DECIMAL   NO-UNDO.

    ASSIGN cArq = "c:\dados\rel-alugueis.txt".

    OUTPUT TO VALUE(cArq).
    FOR EACH Alugueis NO-LOCK,
        FIRST Clientes WHERE Clientes.CodCliente = Alugueis.CodCliente NO-LOCK,
        FIRST Cidades WHERE Cidades.CodCidade = Clientes.CodCidade NO-LOCK
        BY Alugueis.CodAluguel:

        PUT "Aluguel" AT 50 SKIP.
        PUT "Aluguel: " Alugueis.CodAluguel FORMAT ">>>>9" AT 0 SKIP.
        PUT "Data:" AT 0.
        PUT Alugueis.DatAluguel FORMAT "99/99/9999" AT 0 SKIP.
        PUT "Nome: " Clientes.CodCliente FORMAT ">>>>9" "-" Clientes.NomCliente AT 0 SKIP.
        PUT "Endereco: " AT 1.
        PUT (Clientes.CodEndereco).
        PUT  " / ".
        PUT TRIM(Cidades.NomCidade).
        PUT "-".
        PUT (Cidades.CodUF) SKIP.
        PUT "Observacao:" (Alugueis.Observacao) AT 0 SKIP(2).
        PUT "Item Filme" AT 1.
        PUT "Quantidade" AT 40.
        PUT "Valor" AT 60 SKIP.
        PUT "Total" AT 1 SKIP.
        PUT "--------------------------------------------------------------------------------------------------------" AT 1.

        ASSIGN dTotalAluguel = 0.
        FOR EACH Aluguel_filmes WHERE Aluguel_filmes.CodAluguel = Alugueis.CodAluguel NO-LOCK,
            FIRST Filmes WHERE Filmes.CodFilme = Aluguel_filmes.CodFilme NO-LOCK:
            PUT Aluguel_filmes.CodItem FORMAT ">9" AT 1.
            PUT Filmes.CodFilme FORMAT ">9" "-" Filmes.NomFilme FORMAT "x(25)" AT 5.
            PUT Aluguel_filmes.NumQuantidade FORMAT ">>>>>9" AT 45.
            PUT Filmes.ValFilme FORMAT ">>>>>>>9.99" AT 60 SKIP.
            PUT Aluguel_filmes.ValTotal FORMAT ">>>>>>>9.99" AT 1 SKIP.
            ASSIGN dTotalAluguel = dTotalAluguel + Aluguel_filmes.ValTotal.
        END.

        PUT "Total Aluguel =" AT 40.
        PUT dTotalAluguel FORMAT ">>>>>>>9.99" SKIP(2).
        PUT SKIP(2).
    END.
    OUTPUT CLOSE.

    OS-COMMAND NO-WAIT VALUE("notepad.exe " + cArq).
    MESSAGE "Relatorio gerado em:" SKIP cArq
            VIEW-AS ALERT-BOX INFORMATION.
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

    ASSIGN cArq = "c:\dados\rel-alugueis.xlsx".

    CREATE "Excel.Application" chExcelApp NO-ERROR.
    IF NOT VALID-HANDLE(chExcelApp) THEN DO:
        MESSAGE "Nao foi possivel abrir o Excel. Verifique se o Microsoft Excel esta instalado."
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    chExcelApp:VISIBLE = FALSE.
    chExcelApp:DisplayAlerts = FALSE. /* evita popups de confirmacao (ex: sobrescrever arquivo) */
    chWorkbook  = chExcelApp:Workbooks:ADD().
    chWorksheet = chWorkbook:Worksheets:ITEM(1).
    chWorksheet:NAME = "Alugueis".

    ASSIGN
        chWorksheet:Cells(1,1):VALUE  = "Aluguel"
        chWorksheet:Cells(1,2):VALUE  = "Data"
        chWorksheet:Cells(1,3):VALUE  = "Cliente"
        chWorksheet:Cells(1,4):VALUE  = "Nome Cliente"
        chWorksheet:Cells(1,5):VALUE  = "Endereco"
        chWorksheet:Cells(1,6):VALUE  = "Cidade"
        chWorksheet:Cells(1,7):VALUE  = "UF"
        chWorksheet:Cells(1,8):VALUE  = "Observacao"
        chWorksheet:Cells(1,9):VALUE  = "Filme"
        chWorksheet:Cells(1,10):VALUE = "Quantidade"
        chWorksheet:Cells(1,11):VALUE = "Valor Unit"
        chWorksheet:Cells(1,12):VALUE = "Valor Total Item".

    chWorksheet:Range("A1:L1"):Font:Bold = TRUE.
    chWorksheet:Range("A1:L1"):Interior:ColorIndex = 15.

    iLinha = 2.

    FOR EACH Alugueis NO-LOCK,
        FIRST Clientes WHERE Clientes.CodCliente = Alugueis.CodCliente NO-LOCK,
        FIRST Cidades WHERE Cidades.CodCidade = Clientes.CodCidade NO-LOCK
        BY Alugueis.CodAluguel:

        FOR EACH Aluguel_filmes WHERE Aluguel_filmes.CodAluguel = Alugueis.CodAluguel NO-LOCK,
            FIRST Filmes WHERE Filmes.CodFilme = Aluguel_filmes.CodFilme NO-LOCK:

            ASSIGN
                chWorksheet:Cells(iLinha,1):VALUE  = Alugueis.CodAluguel
                chWorksheet:Cells(iLinha,2):VALUE  = STRING(Alugueis.DatAluguel,"99/99/9999")
                chWorksheet:Cells(iLinha,3):VALUE  = Clientes.CodCliente
                chWorksheet:Cells(iLinha,4):VALUE  = Clientes.NomCliente
                chWorksheet:Cells(iLinha,5):VALUE  = Clientes.CodEndereco
                chWorksheet:Cells(iLinha,6):VALUE  = Cidades.NomCidade
                chWorksheet:Cells(iLinha,7):VALUE  = Cidades.CodUF
                chWorksheet:Cells(iLinha,8):VALUE  = Alugueis.Observacao
                chWorksheet:Cells(iLinha,9):VALUE  = Filmes.NomFilme
                chWorksheet:Cells(iLinha,10):VALUE = Aluguel_filmes.NumQuantidade
                chWorksheet:Cells(iLinha,11):VALUE = Filmes.ValFilme
                chWorksheet:Cells(iLinha,12):VALUE = Aluguel_filmes.ValTotal.

            iLinha = iLinha + 1.
        END.
    END.

    chWorksheet:Columns("A:L"):AutoFit().

    chWorkbook:SaveAs(cArq, 51, "", "", FALSE, FALSE, 1).
    chExcelApp:QUIT().

    RELEASE OBJECT chWorksheet.
    RELEASE OBJECT chWorkbook.
    RELEASE OBJECT chExcelApp.

    OS-COMMAND NO-WAIT VALUE(cArq).
    MESSAGE "Relatorio gerado em:" SKIP cArq
            VIEW-AS ALERT-BOX INFORMATION.
END PROCEDURE.

/* ============================================================ */
/* WORD - relatorio em documento .docx via OLE Automation         */
/* ============================================================ */
PROCEDURE piExportarWord:
    DEFINE VARIABLE chWordApp     AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chDoc         AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chSel         AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chTable       AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE dTotalAluguel AS DECIMAL    NO-UNDO.
    DEFINE VARIABLE iItens        AS INTEGER    NO-UNDO.
    DEFINE VARIABLE iLinhaTab     AS INTEGER    NO-UNDO.
    DEFINE VARIABLE cArq          AS CHARACTER  NO-UNDO.

    ASSIGN cArq = "c:\dados\rel-alugueis.docx".

    CREATE "Word.Application" chWordApp NO-ERROR.
    IF NOT VALID-HANDLE(chWordApp) THEN DO:
        MESSAGE "Nao foi possivel abrir o Word. Verifique se o Microsoft Word esta instalado."
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    chWordApp:VISIBLE = FALSE.
    chWordApp:DisplayAlerts = 0. /* wdAlertsNone - evita popups de confirmacao */
    chDoc = chWordApp:Documents:ADD().
    chSel = chWordApp:Selection.

    chSel:Font:Size = 16.
    chSel:Font:Bold = TRUE.
    chSel:TypeText("Relatorio de Alugueis").
    chSel:TypeParagraph().
    chSel:Font:Size = 11.
    chSel:Font:Bold = FALSE.
    chSel:TypeParagraph().

    FOR EACH Alugueis NO-LOCK,
        FIRST Clientes WHERE Clientes.CodCliente = Alugueis.CodCliente NO-LOCK,
        FIRST Cidades WHERE Cidades.CodCidade = Clientes.CodCidade NO-LOCK
        BY Alugueis.CodAluguel:

        chSel:Font:Bold = TRUE.
        chSel:Font:Size = 13.
        chSel:TypeText("Aluguel " + STRING(Alugueis.CodAluguel) + " - " + STRING(Alugueis.DatAluguel,"99/99/9999")).
        chSel:TypeParagraph().

        chSel:Font:Bold = FALSE.
        chSel:Font:Size = 11.
        chSel:TypeText("Cliente: " + STRING(Clientes.CodCliente) + " - " + Clientes.NomCliente).
        chSel:TypeParagraph().
        chSel:TypeText("Endereco: " + Clientes.CodEndereco + " / " + TRIM(Cidades.NomCidade) + "-" + Cidades.CodUF).
        chSel:TypeParagraph().
        chSel:TypeText("Observacao: " + Alugueis.Observacao).
        chSel:TypeParagraph().
        chSel:TypeParagraph().

        iItens = 0.
        FOR EACH Aluguel_filmes WHERE Aluguel_filmes.CodAluguel = Alugueis.CodAluguel NO-LOCK:
            iItens = iItens + 1.
        END.

        ASSIGN dTotalAluguel = 0.

        IF iItens > 0 THEN DO:
            chTable = chDoc:Tables:Add(chSel:RANGE, iItens + 1, 4).
            chTable:Borders:ENABLE = TRUE.

            ASSIGN
                chTable:Cell(1,1):RANGE:TEXT = "Filme"
                chTable:Cell(1,2):RANGE:TEXT = "Quantidade"
                chTable:Cell(1,3):RANGE:TEXT = "Valor Unit"
                chTable:Cell(1,4):RANGE:TEXT = "Valor Total".
            /* Acesso a colecao Rows precisa do :ITEM() explicito -
               chTable:Rows(1) direto da erro "'Item' nao e uma propriedade" */
            chTable:Rows:ITEM(1):RANGE:Font:Bold = TRUE.

            iLinhaTab = 2.
            FOR EACH Aluguel_filmes WHERE Aluguel_filmes.CodAluguel = Alugueis.CodAluguel NO-LOCK,
                FIRST Filmes WHERE Filmes.CodFilme = Aluguel_filmes.CodFilme NO-LOCK:

                ASSIGN
                    chTable:Cell(iLinhaTab,1):RANGE:TEXT = Filmes.NomFilme
                    chTable:Cell(iLinhaTab,2):RANGE:TEXT = STRING(Aluguel_filmes.NumQuantidade)
                    chTable:Cell(iLinhaTab,3):RANGE:TEXT = STRING(Filmes.ValFilme, ">>>>>>>9.99")
                    chTable:Cell(iLinhaTab,4):RANGE:TEXT = STRING(Aluguel_filmes.ValTotal, ">>>>>>>9.99").

                ASSIGN dTotalAluguel = dTotalAluguel + Aluguel_filmes.ValTotal.
                iLinhaTab = iLinhaTab + 1.
            END.

            RELEASE OBJECT chTable.

            chWordApp:Selection:START = chDoc:Content:END - 1.
            chWordApp:Selection:END   = chDoc:Content:END - 1.
            chSel:TypeParagraph().
        END.

        chSel:Font:Bold = TRUE.
        chSel:TypeText("Total Aluguel: " + STRING(dTotalAluguel, ">>>>>>>9.99")).
        chSel:Font:Bold = FALSE.
        chSel:TypeParagraph().
        chSel:TypeParagraph().
    END.

    chDoc:SaveAs(cArq, 16, FALSE, "", TRUE, "", FALSE).
    chWordApp:QUIT().

    RELEASE OBJECT chSel.
    RELEASE OBJECT chDoc.
    RELEASE OBJECT chWordApp.

    OS-COMMAND NO-WAIT VALUE(cArq).
    MESSAGE "Relatorio gerado em:" SKIP cArq
            VIEW-AS ALERT-BOX INFORMATION.
END PROCEDURE.
