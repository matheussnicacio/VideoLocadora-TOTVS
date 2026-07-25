USING Progress.Json.ObjectModel.JsonArray FROM PROPATH.
USING Progress.Json.ObjectModel.JsonObject FROM PROPATH.

CURRENT-WINDOW:HIDDEN = YES.

DEFINE BUTTON bt-pri LABEL "<<" SIZE 5 BY 1.
DEFINE BUTTON bt-ant LABEL "<" SIZE 5 BY 1.
DEFINE BUTTON bt-prox LABEL ">" SIZE 5 BY 1.
DEFINE BUTTON bt-ult LABEL ">>" SIZE 5 BY 1.
DEFINE BUTTON bt-add LABEL "Adicionar" SIZE 12 BY 1.
DEFINE BUTTON bt-mod LABEL "Modificar" SIZE 12 BY 1.
DEFINE BUTTON bt-del LABEL "Eliminar" SIZE 12 BY 1.
DEFINE BUTTON bt-save LABEL "Salvar" SIZE 12 BY 1.
DEFINE BUTTON bt-canc LABEL "Cancelar" SIZE 12 BY 1.
DEFINE BUTTON bt-export LABEL "Exportar" SIZE 12 BY 1.
DEFINE BUTTON bt-sair LABEL "Sair" SIZE 12 BY 1 AUTO-ENDKEY.

DEFINE VARIABLE cAction AS CHARACTER NO-UNDO.

DEFINE VARIABLE iCodFilmeAtualGlobal AS INTEGER NO-UNDO INITIAL 0.

DEFINE QUERY qFilmes FOR Filmes SCROLLING.
DEFINE BUFFER bFilmes FOR Filmes.

DEFINE FRAME f-filmes
    bt-pri AT 10
    bt-ant 
    bt-prox 
    bt-ult SPACE(3) 
    bt-add bt-mod bt-del bt-export SPACE(3)
    bt-save bt-canc SPACE(3)
    bt-sair SKIP(2)
    Filmes.CodFilme COLON 20 LABEL "Codigo"
    Filmes.NomFilme COLON 20 LABEL "Filme"
    Filmes.CodGenero COLON 20 LABEL "Genero"
    Filmes.ValFilme COLON 20 LABEL "Valor"
    Filmes.DesSinopse COLON 20 LABEL "Sinopse" VIEW-AS EDITOR SIZE 50 BY 3 SCROLLBAR-VERTICAL
    WITH SIDE-LABELS THREE-D SIZE 140 BY 16
         VIEW-AS DIALOG-BOX TITLE "Filmes".

/* Eventos de navegação */
ON 'choose' OF bt-pri DO:
    GET FIRST qFilmes.
    RUN piAtualizaContexto.
    RUN piMostra.
END.

ON 'choose' OF bt-ant DO:
    GET PREV qFilmes.
    IF NOT AVAILABLE Filmes THEN
        GET LAST qFilmes.
    RUN piAtualizaContexto.
    RUN piMostra.
END.

ON 'choose' OF bt-prox DO:
    GET NEXT qFilmes.
    IF NOT AVAILABLE Filmes THEN
        GET FIRST qFilmes.
    RUN piAtualizaContexto.
    RUN piMostra.
END.

ON 'choose' OF bt-ult DO:
    GET LAST qFilmes.
    RUN piAtualizaContexto.
    RUN piMostra.
END.

/* Evento adicionar */
ON 'choose' OF bt-add DO:
    DEFINE VARIABLE iProxCod AS INTEGER NO-UNDO.

    ASSIGN cAction = "add".
    RUN piHabilitaBotoes (INPUT FALSE).
    RUN piHabilitaCampos (INPUT TRUE).
    
    CLEAR FRAME f-filmes.
    /* CodFilme sempre recebe o valor da sequencia na inclusao */
    ASSIGN iProxCod = NEXT-VALUE(seqFilme)
           iCodFilmeAtualGlobal = iProxCod.
    DISPLAY iProxCod @ Filmes.CodFilme WITH FRAME f-filmes.
    ASSIGN Filmes.DesSinopse:SCREEN-VALUE IN FRAME f-filmes = "".
    APPLY "ENTRY" TO Filmes.NomFilme IN FRAME f-filmes.
END.

/* Evento modificar */
ON 'choose' OF bt-mod DO:
    IF NOT AVAILABLE Filmes THEN RETURN.
    
    ASSIGN cAction = "mod"
           iCodFilmeAtualGlobal = Filmes.CodFilme.
    RUN piHabilitaBotoes (INPUT FALSE).
    RUN piHabilitaCampos (INPUT TRUE).
    
    RUN piMostra.
    APPLY "ENTRY" TO Filmes.NomFilme IN FRAME f-filmes.
END.

/* Evento eliminar */
ON 'choose' OF bt-del DO:
    DEFINE VARIABLE lConf AS LOGICAL NO-UNDO.
    
    IF NOT AVAILABLE Filmes THEN RETURN.
    
    FIND FIRST Aluguel_filmes WHERE Aluguel_filmes.CodFilme = Filmes.CodFilme NO-LOCK NO-ERROR.
    IF AVAILABLE Aluguel_filmes THEN DO:
        MESSAGE "Nao e possivel eliminar este filme pois esta sendo utilizado em um Aluguel!"
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.
    
    MESSAGE "Confirma a eliminacao do filme" Filmes.CodFilme "- " Filmes.NomFilme "?"
            UPDATE lConf
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Eliminacao".
                
    IF lConf THEN DO:
        FIND bFilmes WHERE bFilmes.CodFilme = Filmes.CodFilme EXCLUSIVE-LOCK NO-ERROR.
        IF AVAILABLE bFilmes THEN DO:
            DELETE bFilmes.
            ASSIGN iCodFilmeAtualGlobal = 0.
            RUN piOpenQuery.
            RUN piMostra.
        END.
    END.
END.

/* Evento salvar */
ON 'choose' OF bt-save DO:
    DEFINE VARIABLE cNome AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cGenero AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cSinopse AS CHARACTER NO-UNDO.
    DEFINE VARIABLE dValor AS DECIMAL NO-UNDO.
    DEFINE VARIABLE iCodFilme AS INTEGER NO-UNDO.
    
    ASSIGN cNome = Filmes.NomFilme:SCREEN-VALUE IN FRAME f-filmes
           cGenero = Filmes.CodGenero:SCREEN-VALUE IN FRAME f-filmes
           cSinopse = Filmes.DesSinopse:SCREEN-VALUE IN FRAME f-filmes
           dValor = DECIMAL(Filmes.ValFilme:SCREEN-VALUE IN FRAME f-filmes) NO-ERROR.
    ASSIGN iCodFilme = INTEGER(Filmes.CodFilme:SCREEN-VALUE IN FRAME f-filmes) NO-ERROR.
           
    /* Validações - todos os campos de Filmes sao mandatorios no schema */
    IF cNome = "" OR cNome = ? THEN DO:
        MESSAGE "Nome do filme e obrigatorio!" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO Filmes.NomFilme IN FRAME f-filmes.
        RETURN.
    END.
    
    IF cGenero = "" OR cGenero = ? THEN DO:
        MESSAGE "Genero e obrigatorio!" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO Filmes.CodGenero IN FRAME f-filmes.
        RETURN.
    END.
    
    IF dValor <= 0 OR dValor = ? THEN DO:
        MESSAGE "Valor deve ser maior que zero!" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO Filmes.ValFilme IN FRAME f-filmes.
        RETURN.
    END.
    
    IF cSinopse = "" OR cSinopse = ? THEN DO:
        MESSAGE "Sinopse e obrigatoria!" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO Filmes.DesSinopse IN FRAME f-filmes.
        RETURN.
    END.

    IF cAction = "add" THEN DO:
        CREATE bFilmes.
        ASSIGN bFilmes.CodFilme = iCodFilme
               iCodFilmeAtualGlobal = iCodFilme.
    END.
    ELSE IF cAction = "mod" THEN DO:
        FIND bFilmes WHERE bFilmes.CodFilme = Filmes.CodFilme EXCLUSIVE-LOCK NO-ERROR.
        IF AVAILABLE bFilmes THEN
            ASSIGN iCodFilmeAtualGlobal = bFilmes.CodFilme.
    END.
    
    IF AVAILABLE bFilmes THEN DO:
        ASSIGN bFilmes.NomFilme = cNome
               bFilmes.CodGenero = cGenero
               bFilmes.ValFilme = dValor
               bFilmes.DesSinopse = cSinopse.
    END.

    MESSAGE "Filme gravado com sucesso!"
            VIEW-AS ALERT-BOX INFORMATION.

    RUN piHabilitaBotoes (INPUT TRUE).
    RUN piHabilitaCampos (INPUT FALSE).
    RUN piOpenQuery.
    RUN piMostra.
END.

/* Evento cancelar */
ON 'choose' OF bt-canc DO:

    ASSIGN iCodFilmeAtualGlobal = IF AVAILABLE Filmes THEN Filmes.CodFilme ELSE 0.

    RUN piHabilitaBotoes (INPUT TRUE).
    RUN piHabilitaCampos (INPUT FALSE).
    RUN piOpenQuery.
    RUN piMostra.
END.

/* Evento exportar */
ON CHOOSE OF bt-export DO:
    RUN piExportar.
END.

/* Inicialização */
RUN piOpenQuery.
APPLY "choose" TO bt-pri.

ENABLE ALL WITH FRAME f-filmes.

RUN piHabilitaBotoes (INPUT TRUE).
RUN piHabilitaCampos (INPUT FALSE).

WAIT-FOR WINDOW-CLOSE OF FRAME f-filmes.

/* Procedures internas */
PROCEDURE piAtualizaContexto:
    ASSIGN iCodFilmeAtualGlobal = IF AVAILABLE Filmes THEN Filmes.CodFilme ELSE 0.
END PROCEDURE.

PROCEDURE piMostra:
    IF AVAILABLE Filmes THEN DO:
        DISPLAY Filmes.CodFilme Filmes.NomFilme Filmes.CodGenero 
                Filmes.ValFilme Filmes.DesSinopse
                WITH FRAME f-filmes.
    END.
    ELSE DO:
        CLEAR FRAME f-filmes.
        ASSIGN Filmes.DesSinopse:SCREEN-VALUE IN FRAME f-filmes = "".
    END.
END PROCEDURE.

PROCEDURE piOpenQuery:

    DEFINE VARIABLE lPosicionado AS LOGICAL NO-UNDO INITIAL FALSE.

    OPEN QUERY qFilmes FOR EACH Filmes NO-LOCK.

    IF iCodFilmeAtualGlobal > 0 THEN DO:
        GET FIRST qFilmes.
        DO WHILE AVAILABLE Filmes AND NOT lPosicionado:
            IF Filmes.CodFilme = iCodFilmeAtualGlobal THEN
                ASSIGN lPosicionado = TRUE.
            ELSE
                GET NEXT qFilmes.
        END.
    END.

    IF NOT lPosicionado THEN
        GET FIRST qFilmes.

    RUN piAtualizaContexto.
END PROCEDURE.

PROCEDURE piHabilitaBotoes:
    DEFINE INPUT PARAMETER pEnable AS LOGICAL NO-UNDO.

    DO WITH FRAME f-filmes:
        ASSIGN bt-pri:SENSITIVE = pEnable
               bt-ant:SENSITIVE = pEnable
               bt-prox:SENSITIVE = pEnable
               bt-ult:SENSITIVE = pEnable
               bt-add:SENSITIVE = pEnable
               bt-mod:SENSITIVE = pEnable
               bt-del:SENSITIVE = pEnable
               bt-export:SENSITIVE = pEnable
               bt-sair:SENSITIVE = pEnable
               bt-save:SENSITIVE = NOT pEnable
               bt-canc:SENSITIVE = NOT pEnable.
    END.
END PROCEDURE.

PROCEDURE piHabilitaCampos:
    DEFINE INPUT PARAMETER pEnable AS LOGICAL NO-UNDO.

    DO WITH FRAME f-filmes:
        ASSIGN Filmes.CodFilme:SENSITIVE = FALSE  
               Filmes.NomFilme:SENSITIVE = pEnable
               Filmes.CodGenero:SENSITIVE = pEnable
               Filmes.ValFilme:SENSITIVE = pEnable
               Filmes.DesSinopse:SENSITIVE = pEnable.
    END.
END PROCEDURE.

PROCEDURE piExportar:
    DEFINE VARIABLE cArqCSV AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cArqJSON AS CHARACTER NO-UNDO.
    DEFINE VARIABLE aFilmes AS JsonArray NO-UNDO.
    DEFINE VARIABLE oFilme AS JsonObject NO-UNDO.
    
    ASSIGN cArqCSV = "c:\dados\filmes.csv"
           cArqJSON = "c:\dados\filmes.json".
    
    /* Exporta CSV */
    OUTPUT TO VALUE(cArqCSV).
    PUT UNFORMATTED "Codigo;Filme;Genero;Valor;Sinopse" SKIP.
    FOR EACH Filmes NO-LOCK:
        PUT UNFORMATTED 
            Filmes.CodFilme ";"
            Filmes.NomFilme ";"
            Filmes.CodGenero ";"
            Filmes.ValFilme ";"
            Filmes.DesSinopse SKIP.
    END.
    OUTPUT CLOSE.
    
    /* Exporta JSON */
    aFilmes = NEW JsonArray().
    FOR EACH Filmes NO-LOCK:
        oFilme = NEW JsonObject().
        oFilme:add("codigo", Filmes.CodFilme).
        oFilme:add("filme", Filmes.NomFilme).
        oFilme:add("genero", Filmes.CodGenero).
        oFilme:add("valor", Filmes.ValFilme).
        oFilme:add("sinopse", Filmes.DesSinopse).
        aFilmes:add(oFilme).
    END.
    aFilmes:WriteFile(INPUT cArqJSON, INPUT YES, INPUT "utf-8").
    
    MESSAGE "Arquivos exportados:" SKIP
            cArqCSV SKIP
            cArqJSON
            VIEW-AS ALERT-BOX INFORMATION.
END PROCEDURE.




