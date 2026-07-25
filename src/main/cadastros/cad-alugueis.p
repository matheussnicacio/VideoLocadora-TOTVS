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

DEFINE BUTTON bt-add-item LABEL "Adicionar" SIZE 12 BY 1.
DEFINE BUTTON bt-mod-item LABEL "Modificar" SIZE 12 BY 1.
DEFINE BUTTON bt-del-item LABEL "Eliminar" SIZE 12 BY 1.
DEFINE BUTTON bt-save-item LABEL "Salvar" SIZE 12 BY 1.
DEFINE BUTTON bt-canc-item LABEL "Cancelar" SIZE 12 BY 1.

DEFINE VARIABLE cAction AS CHARACTER NO-UNDO.
DEFINE VARIABLE cActionItem AS CHARACTER NO-UNDO.
DEFINE VARIABLE lAluguelNovo AS LOGICAL NO-UNDO INITIAL FALSE.
DEFINE VARIABLE iAluguelAtualGlobal AS INTEGER NO-UNDO INITIAL 0.
DEFINE VARIABLE iCodigoItem AS INTEGER NO-UNDO. 

DEFINE QUERY qAlugueis FOR Alugueis, Clientes, Cidades SCROLLING.
DEFINE QUERY qItens FOR Aluguel_filmes, Filmes SCROLLING.

DEFINE BUFFER bufAlugueisWork FOR Alugueis.
DEFINE BUFFER bufClientesWork FOR Clientes.
DEFINE BUFFER bufCidadesWork FOR Cidades.
DEFINE BUFFER bufItensWork FOR Aluguel_filmes.
DEFINE BUFFER bufFilmesWork FOR Filmes.

/* Browse para os filmes do aluguel */
DEFINE BROWSE brw-itens QUERY qItens NO-LOCK DISPLAY
    Aluguel_filmes.CodItem COLUMN-LABEL "Item" FORMAT ">>>>9" WIDTH 6
    Aluguel_filmes.CodFilme COLUMN-LABEL "Codigo" FORMAT ">>>>9" WIDTH 8
    Filmes.NomFilme COLUMN-LABEL "Filme" FORMAT "x(30)" WIDTH 35
    Aluguel_filmes.NumQuantidade COLUMN-LABEL "Qtd" FORMAT ">>>>9" WIDTH 8
    Filmes.ValFilme COLUMN-LABEL "Valor Un." FORMAT ">>>>>>>9.99" WIDTH 13
    Aluguel_filmes.ValTotal COLUMN-LABEL "Total" FORMAT ">>>>>>>9.99" WIDTH 13
    WITH NO-ROW-MARKERS SEPARATORS SIZE 95 BY 10 FIT-LAST-COLUMN.

DEFINE FRAME f-alugueis
    bt-pri AT 10
    bt-ant 
    bt-prox 
    bt-ult SPACE(3) 
    bt-add bt-mod bt-del bt-export SPACE(3)
    bt-save bt-canc SPACE(3)
    bt-sair SKIP(1)
    Alugueis.CodAluguel COLON 20 LABEL "Aluguel" FORMAT ">>>>9"
    Alugueis.DatAluguel COLON 55 LABEL "Data" FORMAT "99/99/9999" SKIP
    Alugueis.CodCliente COLON 20 LABEL "Cliente" FORMAT ">>>>9"    
    Clientes.NomCliente AT 35 FORMAT "x(40)" NO-LABELS SKIP
    Clientes.CodEndereco COLON 20 LABEL "Endereco" FORMAT "x(50)" SKIP
    Clientes.CodCidade COLON 20 LABEL "Cidade" FORMAT ">>>>9"
    Cidades.NomCidade AT 35 FORMAT "x(30)" NO-LABELS SKIP
    Alugueis.Observacao COLON 20 LABEL "Observacao" FORMAT "x(60)" SKIP(1)
    "FILMES DO ALUGUEL:" AT 10 SKIP
    brw-itens AT 10 SKIP(1)
    bt-add-item AT 10 bt-mod-item bt-del-item SPACE(3)
    "Total:" Alugueis.ValAluguel NO-LABEL FORMAT ">>>>>>>9.99" SKIP
    WITH SIDE-LABELS THREE-D SIZE 160 BY 40
         VIEW-AS DIALOG-BOX TITLE "Alugueis".

/* Frame para edição de filme do aluguel */
DEFINE FRAME f-item
    "EDICAO DE FILME DO ALUGUEL" AT 5 SKIP
    Aluguel_filmes.CodItem COLON 20 LABEL "Codigo Item" FORMAT ">>>>9" SKIP
    Aluguel_filmes.CodFilme COLON 20 LABEL "Codigo Filme" FORMAT ">>>>9"
    "Pressione F4 para listar filmes" AT 35 SKIP
    Filmes.NomFilme COLON 20 FORMAT "x(50)" LABEL "Filme" SKIP
    Filmes.ValFilme COLON 20 LABEL "Valor Unitario" FORMAT ">>>>>>>9.99" SKIP
    Aluguel_filmes.NumQuantidade COLON 20 LABEL "Quantidade" FORMAT ">>>>9" SKIP
    Aluguel_filmes.ValTotal COLON 20 LABEL "Valor Total" FORMAT ">>>>>>>9.99" SKIP(1)
    bt-save-item AT 15 bt-canc-item
    WITH SIDE-LABELS THREE-D SIZE 75 BY 15 OVERLAY
         VIEW-AS DIALOG-BOX TITLE "Filmes A Alugar".

DEFINE FRAME f-input-item
    iCodigoItem COLON 15 LABEL "Codigo do Item" FORMAT ">>>>9"
    WITH SIDE-LABELS CENTERED TITLE "Modificar Item" VIEW-AS DIALOG-BOX.

DEFINE FRAME f-input-item-del  
    iCodigoItem COLON 15 LABEL "Codigo do Item" FORMAT ">>>>9"
    WITH SIDE-LABELS CENTERED TITLE "Eliminar Item" VIEW-AS DIALOG-BOX.

/* Eventos de navegação */
ON 'choose' OF bt-pri DO:
    GET FIRST qAlugueis.
    RUN piAtualizaContexto.
    RUN piMostra.
    RUN piRefreshItens.
    ASSIGN lAluguelNovo = FALSE.
END.

ON 'choose' OF bt-ant DO:
    GET PREV qAlugueis.
    IF NOT AVAILABLE Alugueis THEN DO:
        /* Chegou antes do primeiro registro: volta para o ultimo (wraparound) */
        GET LAST qAlugueis.
    END.
    RUN piAtualizaContexto.
    RUN piMostra.
    RUN piRefreshItens.
    ASSIGN lAluguelNovo = FALSE.
END.

ON 'choose' OF bt-prox DO:
    GET NEXT qAlugueis.
    IF NOT AVAILABLE Alugueis THEN DO:
        /* Chegou depois do ultimo registro: volta para o primeiro (wraparound) */
        GET FIRST qAlugueis.
    END.
    RUN piAtualizaContexto.
    RUN piMostra.
    RUN piRefreshItens.
    ASSIGN lAluguelNovo = FALSE.
END.

ON 'choose' OF bt-ult DO:
    GET LAST qAlugueis.
    RUN piAtualizaContexto.
    RUN piMostra.
    RUN piRefreshItens.
    ASSIGN lAluguelNovo = FALSE.
END.

/* Evento adicionar aluguel */
ON 'choose' OF bt-add DO:
    DEFINE VARIABLE iProxCod AS INTEGER NO-UNDO.
    
    IF cAction = "add" THEN DO:
        MESSAGE "Ja esta em modo de adicao de aluguel!" SKIP
                "Complete a operação atual ou cancele."
                VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.
    
    ASSIGN cAction = "add"
           lAluguelNovo = TRUE.
    
    RUN piHabilitaBotoes (INPUT FALSE).
    RUN piHabilitaCampos (INPUT TRUE).
    
    CLEAR FRAME f-alugueis.
    
    /* CodAluguel sempre recebe o valor da sequencia na inclusao */
    ASSIGN iProxCod = NEXT-VALUE(seqAluguel)
           iAluguelAtualGlobal = iProxCod.

    /* Reabre a query de itens filtrando pelo codigo do aluguel novo
       (que ainda nao tem nenhum item gravado). Sem esta chamada, o
       browse continuava mostrando os itens do aluguel visualizado
       anteriormente, pois qItens nunca era reaberta aqui. */
    RUN piRefreshItens.
    
    DISPLAY iProxCod @ Alugueis.CodAluguel WITH FRAME f-alugueis.
    DISPLAY TODAY @ Alugueis.DatAluguel WITH FRAME f-alugueis.
    DISPLAY 0 @ Alugueis.ValAluguel WITH FRAME f-alugueis.
    ASSIGN Alugueis.Observacao:SCREEN-VALUE IN FRAME f-alugueis = "".
    
    ASSIGN Alugueis.CodAluguel:SENSITIVE IN FRAME f-alugueis = FALSE.
    
    MESSAGE "Novo aluguel iniciado com codigo:" iProxCod SKIP
            "Informe os dados obrigatorios. Voce ja pode adicionar os" SKIP
            "filmes e, por ultimo, usar 'Salvar' para gravar tudo."
            VIEW-AS ALERT-BOX INFORMATION.
    
    APPLY "ENTRY" TO Alugueis.CodCliente IN FRAME f-alugueis.
END.

/* Evento modificar aluguel */
ON 'choose' OF bt-mod DO:
    IF NOT AVAILABLE Alugueis THEN DO:
        MESSAGE "Selecione um aluguel para modificar!" 
                VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.
    
    ASSIGN cAction = "mod"
           lAluguelNovo = FALSE
           iAluguelAtualGlobal = Alugueis.CodAluguel.
           
    RUN piHabilitaBotoes (INPUT FALSE).
    RUN piHabilitaCampos (INPUT TRUE).
    
    ASSIGN Alugueis.CodAluguel:SENSITIVE IN FRAME f-alugueis = FALSE.
    
    RUN piMostra.
    APPLY "ENTRY" TO Alugueis.CodCliente IN FRAME f-alugueis.
END.

/* Evento eliminar aluguel */
ON 'choose' OF bt-del DO:
    DEFINE VARIABLE lConf AS LOGICAL NO-UNDO.
    DEFINE VARIABLE iItensExcluidos AS INTEGER NO-UNDO.
    
    IF NOT AVAILABLE Alugueis THEN DO:
        MESSAGE "Selecione um aluguel para eliminar!" 
                VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.
    
    FOR EACH bufItensWork WHERE bufItensWork.CodAluguel = Alugueis.CodAluguel NO-LOCK:
        iItensExcluidos = iItensExcluidos + 1.
    END.
    
    MESSAGE "Confirma a eliminacao do aluguel" Alugueis.CodAluguel "?" SKIP
            "Serao eliminados" iItensExcluidos "filmes em cascata."
            UPDATE lConf
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Eliminacao em Cascata".
                
    IF lConf THEN DO:

        FOR EACH bufItensWork WHERE bufItensWork.CodAluguel = Alugueis.CodAluguel:
            DELETE bufItensWork.
        END.
        
        FIND bufAlugueisWork WHERE bufAlugueisWork.CodAluguel = Alugueis.CodAluguel EXCLUSIVE-LOCK NO-ERROR.
        IF AVAILABLE bufAlugueisWork THEN DO:
            DELETE bufAlugueisWork.
            ASSIGN iAluguelAtualGlobal = 0.
            RUN piOpenQuery.
            RUN piMostra.
            RUN piRefreshItens.
            ASSIGN lAluguelNovo = FALSE.
            
            MESSAGE "Aluguel e filmes eliminados com sucesso!"
                    VIEW-AS ALERT-BOX INFORMATION.
        END.
    END.
END.

/* Validação do cliente */
ON 'leave' OF Alugueis.CodCliente IN FRAME f-alugueis DO:
    DEFINE VARIABLE lValid AS LOGICAL NO-UNDO.
    DEFINE VARIABLE iCliente AS INTEGER NO-UNDO.
    
    ASSIGN iCliente = INTEGER(Alugueis.CodCliente:SCREEN-VALUE IN FRAME f-alugueis) NO-ERROR.
    
    IF iCliente = 0 OR iCliente = ? THEN DO:
        MESSAGE "Codigo do cliente e obrigatorio!"
                VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
    
    RUN piValidaClienteCompleto (INPUT iCliente, OUTPUT lValid).
    IF lValid = NO THEN DO:
        RETURN NO-APPLY.
    END.
    
    IF AVAILABLE bufClientesWork THEN DO:
        DISPLAY bufClientesWork.NomCliente @ Clientes.NomCliente 
                bufClientesWork.CodEndereco @ Clientes.CodEndereco
                bufClientesWork.CodCidade @ Clientes.CodCidade
                WITH FRAME f-alugueis.
        
        IF AVAILABLE bufCidadesWork THEN DO:
            DISPLAY bufCidadesWork.NomCidade @ Cidades.NomCidade WITH FRAME f-alugueis NO-ERROR.
        END.
        ELSE DO:

            DISPLAY "" @ Cidades.NomCidade WITH FRAME f-alugueis NO-ERROR.
        END.
    END.
END.

/* Evento salvar aluguel */
ON 'choose' OF bt-save DO:
    DEFINE VARIABLE iCliente AS INTEGER NO-UNDO.
    DEFINE VARIABLE dData AS DATE NO-UNDO.
    DEFINE VARIABLE cObs AS CHARACTER NO-UNDO.
    DEFINE VARIABLE lValid AS LOGICAL NO-UNDO.
    DEFINE VARIABLE iCodAluguel AS INTEGER NO-UNDO.
    
    ASSIGN iCliente = INTEGER(Alugueis.CodCliente:SCREEN-VALUE IN FRAME f-alugueis) NO-ERROR.
    ASSIGN dData = DATE(Alugueis.DatAluguel:SCREEN-VALUE IN FRAME f-alugueis) NO-ERROR.
    ASSIGN cObs = Alugueis.Observacao:SCREEN-VALUE IN FRAME f-alugueis.
    ASSIGN iCodAluguel = INTEGER(Alugueis.CodAluguel:SCREEN-VALUE IN FRAME f-alugueis) NO-ERROR.
    
    RUN piValidaClienteCompleto (INPUT iCliente, OUTPUT lValid).
    IF lValid = NO THEN DO:
        MESSAGE "Cliente deve ser valido para gravar o aluguel!"
                VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO Alugueis.CodCliente IN FRAME f-alugueis.
        RETURN.
    END.
    
    IF dData = ? THEN DO:
        MESSAGE "Data e obrigatoria!" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO Alugueis.DatAluguel IN FRAME f-alugueis.
        RETURN.
    END.

    IF cAction = "add" AND lAluguelNovo THEN DO:

        CREATE bufAlugueisWork.
        ASSIGN bufAlugueisWork.CodAluguel = iCodAluguel
               bufAlugueisWork.CodCliente = iCliente
               bufAlugueisWork.DatAluguel = dData
               bufAlugueisWork.ValAluguel = 0
               bufAlugueisWork.Observacao = cObs
               iAluguelAtualGlobal = iCodAluguel.
    END.
    ELSE IF cAction = "mod" THEN DO:

        FIND bufAlugueisWork WHERE bufAlugueisWork.CodAluguel = Alugueis.CodAluguel EXCLUSIVE-LOCK NO-ERROR.
        IF AVAILABLE bufAlugueisWork THEN DO:
            ASSIGN bufAlugueisWork.CodCliente = iCliente
                   bufAlugueisWork.DatAluguel = dData
                   bufAlugueisWork.Observacao = cObs.
        END.
    END.
    
    /* Calcula total do aluguel (ja soma os filmes adicionados antes do Salvar) */
    RUN piCalculaTotalAluguel.
    
    MESSAGE "Aluguel gravado com sucesso!"
            VIEW-AS ALERT-BOX INFORMATION.
            
    ASSIGN lAluguelNovo = FALSE.

    RUN piHabilitaBotoes (INPUT TRUE).
    RUN piHabilitaCampos (INPUT FALSE).
    RUN piOpenQuery.
    RUN piMostra.
    RUN piRefreshItens.
END.

/* Evento cancelar aluguel */
ON 'choose' OF bt-canc DO:
    IF lAluguelNovo THEN DO:

        FOR EACH bufItensWork WHERE bufItensWork.CodAluguel = iAluguelAtualGlobal EXCLUSIVE-LOCK:
            DELETE bufItensWork.
        END.
        ASSIGN iAluguelAtualGlobal = 0.
    END.

    ASSIGN lAluguelNovo = FALSE.
    
    RUN piHabilitaBotoes (INPUT TRUE).
    RUN piHabilitaCampos (INPUT FALSE).
    RUN piOpenQuery.
    RUN piMostra.
    RUN piRefreshItens.
END.

/* EVENTOS DOS FILMES DO ALUGUEL */
ON 'choose' OF bt-add-item DO:
    DEFINE VARIABLE iProxItem AS INTEGER NO-UNDO.
    
    IF iAluguelAtualGlobal = 0 THEN DO:
        MESSAGE "Selecione ou inicie um aluguel valido primeiro!" 
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.
    
    IF NOT lAluguelNovo THEN
        RUN piAtualizaContexto.
    
    ASSIGN cActionItem = "add".
    
    RUN piProximoCodigoItemSeguro (INPUT iAluguelAtualGlobal, OUTPUT iProxItem).
    
    CLEAR FRAME f-item ALL.
    DISPLAY iProxItem @ Aluguel_filmes.CodItem WITH FRAME f-item.
    
    DO WITH FRAME f-item:
        ENABLE Aluguel_filmes.CodFilme Aluguel_filmes.NumQuantidade bt-save-item bt-canc-item.
        DISABLE Aluguel_filmes.CodItem Filmes.NomFilme Filmes.ValFilme Aluguel_filmes.ValTotal.
        
        ASSIGN Aluguel_filmes.CodFilme:SENSITIVE = TRUE
               Aluguel_filmes.NumQuantidade:SENSITIVE = TRUE
               bt-save-item:SENSITIVE = TRUE
               bt-canc-item:SENSITIVE = TRUE.
    END.
    
    VIEW FRAME f-item.
    APPLY "ENTRY" TO Aluguel_filmes.CodFilme IN FRAME f-item.
    WAIT-FOR CHOOSE OF bt-save-item OR CHOOSE OF bt-canc-item OR WINDOW-CLOSE OF FRAME f-item.
    
    HIDE FRAME f-item.
END.

/* Modificar filme do aluguel com seleção por código */
ON 'choose' OF bt-mod-item DO:
    DEFINE VARIABLE iCodigoItem AS INTEGER NO-UNDO.
    DEFINE VARIABLE lItemEncontrado AS LOGICAL NO-UNDO INITIAL FALSE.
    DEFINE VARIABLE lConfirma AS LOGICAL NO-UNDO.
    
    IF iAluguelAtualGlobal = 0 THEN DO:
        MESSAGE "Selecione ou inicie um aluguel valido primeiro!" VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.
    
    IF NOT lAluguelNovo THEN
        RUN piAtualizaContexto.
    
    UPDATE iCodigoItem 
        WITH FRAME f-input-item
        TITLE "Modificar Item - Digite o codigo do item:".
    
    IF iCodigoItem = 0 OR iCodigoItem = ? THEN DO:
        MESSAGE "Codigo do item é obrigatorio!" VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.
    
    FIND FIRST bufItensWork WHERE bufItensWork.CodAluguel = iAluguelAtualGlobal 
                               AND bufItensWork.CodItem = iCodigoItem 
                               NO-LOCK NO-ERROR.
    
    IF NOT AVAILABLE bufItensWork THEN DO:
        MESSAGE "Item" iCodigoItem "nao encontrado no aluguel" iAluguelAtualGlobal "!" SKIP
                "Verifique o codigo informado."
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.
    
    FIND FIRST bufFilmesWork WHERE bufFilmesWork.CodFilme = bufItensWork.CodFilme 
                                  NO-LOCK NO-ERROR.
    
    IF NOT AVAILABLE bufFilmesWork THEN DO:
        MESSAGE "ERRO: Filme do item nao encontrado!" SKIP
                "Item pode estar com dados inconsistentes."
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.
    
    MESSAGE "Item encontrado:" SKIP
            "Codigo:" bufItensWork.CodItem SKIP
            "Filme:" bufFilmesWork.NomFilme SKIP
            "Quantidade atual:" bufItensWork.NumQuantidade SKIP
            "Valor atual: R$" bufItensWork.ValTotal SKIP(1)
            "Confirma a modificacao deste item?"
            UPDATE lConfirma
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Confirmar Modificacao".
    
    IF NOT lConfirma THEN RETURN.
    
    FIND FIRST Aluguel_filmes WHERE Aluguel_filmes.CodAluguel = bufItensWork.CodAluguel 
                       AND Aluguel_filmes.CodItem = bufItensWork.CodItem NO-LOCK NO-ERROR.
    
    FIND FIRST Filmes WHERE Filmes.CodFilme = bufItensWork.CodFilme NO-LOCK NO-ERROR.
    
    ASSIGN cActionItem = "mod".
    
    CLEAR FRAME f-item ALL.
    DISPLAY bufItensWork.CodItem @ Aluguel_filmes.CodItem 
            bufItensWork.CodFilme @ Aluguel_filmes.CodFilme 
            bufFilmesWork.NomFilme @ Filmes.NomFilme
            bufFilmesWork.ValFilme @ Filmes.ValFilme 
            bufItensWork.NumQuantidade @ Aluguel_filmes.NumQuantidade 
            bufItensWork.ValTotal @ Aluguel_filmes.ValTotal
            WITH FRAME f-item.
            
    DO WITH FRAME f-item:
        ENABLE Aluguel_filmes.CodFilme Aluguel_filmes.NumQuantidade bt-save-item bt-canc-item.
        DISABLE Aluguel_filmes.CodItem Filmes.NomFilme Filmes.ValFilme Aluguel_filmes.ValTotal.
        
        ASSIGN Aluguel_filmes.CodFilme:SENSITIVE = TRUE
               Aluguel_filmes.NumQuantidade:SENSITIVE = TRUE
               bt-save-item:SENSITIVE = TRUE
               bt-canc-item:SENSITIVE = TRUE.
    END.
    
    VIEW FRAME f-item.
    APPLY "ENTRY" TO Aluguel_filmes.CodFilme IN FRAME f-item.
    WAIT-FOR CHOOSE OF bt-save-item OR CHOOSE OF bt-canc-item OR WINDOW-CLOSE OF FRAME f-item.
    
    HIDE FRAME f-item.
END.

/* Eliminar filme do aluguel com seleção por código */
ON 'choose' OF bt-del-item DO:
    DEFINE VARIABLE lConf AS LOGICAL NO-UNDO.
    DEFINE VARIABLE iCodigoItem AS INTEGER NO-UNDO.
    DEFINE VARIABLE lItemEncontrado AS LOGICAL NO-UNDO INITIAL FALSE.
    
    IF iAluguelAtualGlobal = 0 THEN DO:
        MESSAGE "Selecione ou inicie um aluguel valido primeiro!" VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.
    
    IF NOT lAluguelNovo THEN
        RUN piAtualizaContexto.
    
    UPDATE iCodigoItem 
        WITH FRAME f-input-item-del
        TITLE "Eliminar Item - Digite o codigo do item:".
    
    IF iCodigoItem = 0 OR iCodigoItem = ? THEN DO:
        MESSAGE "Codigo do item e obrigatório!" VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.
    
    FIND FIRST bufItensWork WHERE bufItensWork.CodAluguel = iAluguelAtualGlobal 
                               AND bufItensWork.CodItem = iCodigoItem 
                               NO-LOCK NO-ERROR.
    
    IF NOT AVAILABLE bufItensWork THEN DO:
        MESSAGE "Item" iCodigoItem "nao encontrado no aluguel" iAluguelAtualGlobal "!" SKIP
                "Verifique o codigo informado."
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.
    
    FIND FIRST bufFilmesWork WHERE bufFilmesWork.CodFilme = bufItensWork.CodFilme 
                                  NO-LOCK NO-ERROR.
    
    MESSAGE "Item encontrado:" SKIP
            "Codigo:" bufItensWork.CodItem SKIP
            "Filme:" (IF AVAILABLE bufFilmesWork THEN bufFilmesWork.NomFilme ELSE "Filme nao encontrado") SKIP
            "Quantidade:" bufItensWork.NumQuantidade SKIP
            "Valor: R$" bufItensWork.ValTotal SKIP(1)
            "CONFIRMA A ELIMINACAO DEFINITIVA deste item?"
            UPDATE lConf
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Eliminacao de Item".
                
    IF lConf THEN DO:

        FIND bufItensWork WHERE bufItensWork.CodAluguel = iAluguelAtualGlobal 
                             AND bufItensWork.CodItem = iCodigoItem 
                             EXCLUSIVE-LOCK NO-ERROR.
        
        IF AVAILABLE bufItensWork THEN DO:

            DEFINE VARIABLE cFilmeEliminado AS CHARACTER NO-UNDO.
            DEFINE VARIABLE dValorEliminado AS DECIMAL NO-UNDO.
            
            ASSIGN cFilmeEliminado = (IF AVAILABLE bufFilmesWork THEN bufFilmesWork.NomFilme ELSE "Item " + STRING(iCodigoItem))
                   dValorEliminado = bufItensWork.ValTotal.
            
            DELETE bufItensWork.
            
            RUN piCalculaTotalAluguel.
            RUN piRefreshItens.

            IF NOT lAluguelNovo THEN
                RUN piMostra.
            
            MESSAGE "Item eliminado com sucesso!" SKIP
                    "Item:" iCodigoItem SKIP
                    "Filme:" cFilmeEliminado SKIP
                    "Valor eliminado: R$" dValorEliminado
                    VIEW-AS ALERT-BOX INFORMATION.
        END.
        ELSE DO:
            MESSAGE "ERRO: Nao foi possível obter acesso exclusivo ao item!" SKIP
                    "O item pode estar sendo usado por outro processo."
                    VIEW-AS ALERT-BOX ERROR.
        END.
    END.
END.

/* Validação do filme no item */
ON 'leave' OF Aluguel_filmes.CodFilme IN FRAME f-item DO:
    DEFINE VARIABLE lValid AS LOGICAL NO-UNDO.
    DEFINE VARIABLE iFilme AS INTEGER NO-UNDO.
    
    ASSIGN iFilme = INTEGER(Aluguel_filmes.CodFilme:SCREEN-VALUE IN FRAME f-item) NO-ERROR.
    
    IF iFilme = 0 OR iFilme = ? THEN DO:
        MESSAGE "Codigo do filme e obrigatorio!"
                VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
    
    RUN piValidaFilme (INPUT iFilme, OUTPUT lValid).
    IF lValid = NO THEN DO:
        RETURN NO-APPLY.
    END.
    
    DISPLAY bufFilmesWork.NomFilme @ Filmes.NomFilme 
            bufFilmesWork.ValFilme @ Filmes.ValFilme 
            WITH FRAME f-item.
    RUN piCalculaItemTotal.
END.

/* F4 para listar filmes */
ON 'F4' OF Aluguel_filmes.CodFilme IN FRAME f-item DO:
    RUN piListaFilmes.
END.

ON 'leave' OF Aluguel_filmes.NumQuantidade IN FRAME f-item DO:
    RUN piCalculaItemTotal.
END.

/* Salvar filme do aluguel */
ON 'choose' OF bt-save-item DO:
    DEFINE VARIABLE iFilme AS INTEGER NO-UNDO.
    DEFINE VARIABLE iQtd AS INTEGER NO-UNDO.
    DEFINE VARIABLE lValid AS LOGICAL NO-UNDO.
    DEFINE VARIABLE iItemAtual AS INTEGER NO-UNDO.
    DEFINE VARIABLE lItemExiste AS LOGICAL NO-UNDO.
    
    ASSIGN iFilme = INTEGER(Aluguel_filmes.CodFilme:SCREEN-VALUE IN FRAME f-item) NO-ERROR.
    ASSIGN iQtd = INTEGER(Aluguel_filmes.NumQuantidade:SCREEN-VALUE IN FRAME f-item) NO-ERROR.
    ASSIGN iItemAtual = INTEGER(Aluguel_filmes.CodItem:SCREEN-VALUE IN FRAME f-item) NO-ERROR.
    
    RUN piValidaFilme (INPUT iFilme, OUTPUT lValid).
    IF lValid = NO THEN DO:
        MESSAGE "Filme deve ser valido para gravar o item!"
                VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO Aluguel_filmes.CodFilme IN FRAME f-item.
        RETURN.
    END.
    
    IF iQtd <= 0 OR iQtd = ? THEN DO:
        MESSAGE "Quantidade deve ser maior que zero!" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO Aluguel_filmes.NumQuantidade IN FRAME f-item.
        RETURN.
    END.
    
    IF cActionItem = "add" THEN DO:

        REPEAT:
            FIND FIRST bufItensWork WHERE bufItensWork.CodAluguel = iAluguelAtualGlobal
                                       AND bufItensWork.CodItem = iItemAtual
                                       NO-LOCK NO-ERROR.
            
            IF NOT AVAILABLE bufItensWork THEN DO:
                LEAVE.
            END.
            ELSE DO:
                ASSIGN iItemAtual = iItemAtual + 1.
            END.
            
            IF iItemAtual > 9999 THEN DO:
                MESSAGE "ERRO: Nao foi possível gerar codigo de item!" VIEW-AS ALERT-BOX ERROR.
                RETURN.
            END.
        END.
        
        CREATE bufItensWork.
        ASSIGN bufItensWork.CodAluguel = iAluguelAtualGlobal
               bufItensWork.CodItem = iItemAtual
               bufItensWork.CodFilme = iFilme
               bufItensWork.NumQuantidade = iQtd
               bufItensWork.ValTotal = bufFilmesWork.ValFilme * iQtd.
    END.
    ELSE IF cActionItem = "mod" THEN DO:

        FIND bufItensWork WHERE bufItensWork.CodAluguel = iAluguelAtualGlobal
                             AND bufItensWork.CodItem = iItemAtual 
                             EXCLUSIVE-LOCK NO-ERROR.
        IF AVAILABLE bufItensWork THEN DO:
            ASSIGN bufItensWork.CodFilme = iFilme
                   bufItensWork.NumQuantidade = iQtd
                   bufItensWork.ValTotal = bufFilmesWork.ValFilme * iQtd.
        END.
    END.
    
    MESSAGE "Item gravado com sucesso!" SKIP
            "Item:" iItemAtual SKIP
            "Aluguel:" iAluguelAtualGlobal
            VIEW-AS ALERT-BOX INFORMATION.
    
    RUN piCalculaTotalAluguel.
    RUN piRefreshItens.

    IF NOT lAluguelNovo THEN
        RUN piMostra.
    
    HIDE FRAME f-item.
END.

/* Cancelar item */
ON 'choose' OF bt-canc-item DO:
    HIDE FRAME f-item.
END.

/* Evento exportar */
ON CHOOSE OF bt-export DO:
    RUN piExportar.
END.

/* Inicialização */
RUN piOpenQuery.

ENABLE ALL WITH FRAME f-alugueis.

RUN piHabilitaBotoes (INPUT TRUE).
RUN piHabilitaCampos (INPUT FALSE).

APPLY "choose" TO bt-pri.

WAIT-FOR WINDOW-CLOSE OF FRAME f-alugueis.

PROCEDURE piAtualizaContexto:
    IF AVAILABLE Alugueis THEN DO:
        ASSIGN iAluguelAtualGlobal = Alugueis.CodAluguel.
    END.
    ELSE DO:
        ASSIGN iAluguelAtualGlobal = 0.
    END.
END PROCEDURE.

PROCEDURE piMostra:
    IF AVAILABLE Alugueis THEN DO:

        DISPLAY Alugueis.CodAluguel Alugueis.CodCliente 
                Clientes.NomCliente Clientes.CodEndereco
                Clientes.CodCidade
                Alugueis.DatAluguel Alugueis.ValAluguel 
                Alugueis.Observacao
                WITH FRAME f-alugueis.
        
        IF AVAILABLE Cidades THEN DO:
            DISPLAY Cidades.NomCidade WITH FRAME f-alugueis.
        END.
        ELSE DO:
            DISPLAY "Cidade nao cadastrada" @ Cidades.NomCidade WITH FRAME f-alugueis NO-ERROR.
        END.
    END.
    ELSE DO:
        CLEAR FRAME f-alugueis.
        ASSIGN Alugueis.Observacao:SCREEN-VALUE IN FRAME f-alugueis = "".
    END.
END PROCEDURE.

PROCEDURE piOpenQuery:
    DEFINE VARIABLE rRecord AS ROWID NO-UNDO.
    
    IF iAluguelAtualGlobal > 0 THEN DO:
        FIND FIRST bufAlugueisWork WHERE bufAlugueisWork.CodAluguel = iAluguelAtualGlobal NO-LOCK NO-ERROR.
        IF AVAILABLE bufAlugueisWork THEN
            ASSIGN rRecord = ROWID(bufAlugueisWork).
    END.
    ELSE IF AVAILABLE Alugueis THEN DO:
        ASSIGN rRecord = ROWID(Alugueis).
    END.
    
    OPEN QUERY qAlugueis 
        FOR EACH Alugueis NO-LOCK,
            FIRST Clientes WHERE Clientes.CodCliente = Alugueis.CodCliente NO-LOCK,
            FIRST Cidades WHERE Cidades.CodCidade = Clientes.CodCidade NO-LOCK OUTER-JOIN.
    
    REPOSITION qAlugueis TO ROWID rRecord NO-ERROR.
    
    RUN piAtualizaContexto.
END PROCEDURE.

PROCEDURE piRefreshItens:
    IF AVAILABLE Alugueis AND iAluguelAtualGlobal > 0 THEN DO:
        OPEN QUERY qItens 
            FOR EACH Aluguel_filmes WHERE Aluguel_filmes.CodAluguel = iAluguelAtualGlobal NO-LOCK,
                FIRST Filmes WHERE Filmes.CodFilme = Aluguel_filmes.CodFilme NO-LOCK.
    END.
    ELSE DO:
        CLOSE QUERY qItens.
    END.
END PROCEDURE.

PROCEDURE piHabilitaBotoes:
    DEFINE INPUT PARAMETER pEnable AS LOGICAL NO-UNDO.

    DO WITH FRAME f-alugueis:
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
               bt-canc:SENSITIVE = NOT pEnable

               bt-add-item:SENSITIVE = NOT pEnable
               bt-mod-item:SENSITIVE = NOT pEnable
               bt-del-item:SENSITIVE = NOT pEnable.
    END.
END PROCEDURE.

PROCEDURE piHabilitaCampos:
    DEFINE INPUT PARAMETER pEnable AS LOGICAL NO-UNDO.

    DO WITH FRAME f-alugueis:
        ASSIGN Alugueis.CodAluguel:SENSITIVE = FALSE  
               Alugueis.CodCliente:SENSITIVE = pEnable
               Alugueis.DatAluguel:SENSITIVE = pEnable
               Alugueis.Observacao:SENSITIVE = pEnable
               Alugueis.ValAluguel:SENSITIVE = FALSE. 
        
        ASSIGN Clientes.NomCliente:SENSITIVE = FALSE
               Clientes.CodEndereco:SENSITIVE = FALSE
               Clientes.CodCidade:SENSITIVE = FALSE
               Cidades.NomCidade:SENSITIVE = FALSE.
    END.
END PROCEDURE.

PROCEDURE piValidaClienteCompleto:
    DEFINE INPUT PARAMETER pCodCliente AS INTEGER NO-UNDO.
    DEFINE OUTPUT PARAMETER pValid AS LOGICAL NO-UNDO INITIAL NO.
  
    FIND FIRST bufClientesWork WHERE bufClientesWork.CodCliente = pCodCliente NO-LOCK NO-ERROR.
    IF NOT AVAILABLE bufClientesWork THEN DO:
        MESSAGE "Cliente" pCodCliente "nao existe!" SKIP
                "Informe um codigo de cliente valido."
                VIEW-AS ALERT-BOX ERROR TITLE "Cliente Invalido".
        ASSIGN pValid = NO.
        RETURN.
    END.
    
    IF bufClientesWork.CodCidade <> 0 AND bufClientesWork.CodCidade <> ? THEN DO:
        FIND FIRST bufCidadesWork WHERE bufCidadesWork.CodCidade = bufClientesWork.CodCidade NO-LOCK NO-ERROR.
        IF NOT AVAILABLE bufCidadesWork THEN DO:
            MESSAGE "AVISO: Cliente" pCodCliente "possui codigo de cidade invalido!" SKIP
                    "Cidade:" bufClientesWork.CodCidade "nao existe no cadastro." SKIP(1)
                    "O aluguel pode ser salvo, mas a cidade nao sera exibida." SKIP
                    "Corrija o cadastro do cliente posteriormente."
                    VIEW-AS ALERT-BOX WARNING TITLE "Cidade Invalida".
        END.
    END.
    ELSE DO:
        MESSAGE "AVISO: Cliente" pCodCliente "nao possui cidade cadastrada!" SKIP
                "O aluguel pode ser salvo normalmente."
                VIEW-AS ALERT-BOX WARNING TITLE "Cliente sem Cidade".
    END.
    
    ASSIGN pValid = YES.
END PROCEDURE.

PROCEDURE piValidaFilme:
    DEFINE INPUT PARAMETER pCodFilme AS INTEGER NO-UNDO.
    DEFINE OUTPUT PARAMETER pValid AS LOGICAL NO-UNDO INITIAL NO.
  
    FIND FIRST bufFilmesWork WHERE bufFilmesWork.CodFilme = pCodFilme NO-LOCK NO-ERROR.
    IF NOT AVAILABLE bufFilmesWork THEN DO:
        MESSAGE "Filme" pCodFilme "nao existe!" SKIP
                "Informe um codigo de filme valido ou pressione F4."
                VIEW-AS ALERT-BOX ERROR TITLE "Filme Invalido".
        ASSIGN pValid = NO.
    END.
    ELSE 
       ASSIGN pValid = YES.
END PROCEDURE.

PROCEDURE piCalculaItemTotal:
    DEFINE VARIABLE iQtd AS INTEGER NO-UNDO.
    DEFINE VARIABLE dValor AS DECIMAL NO-UNDO.
    
    ASSIGN iQtd = INTEGER(Aluguel_filmes.NumQuantidade:SCREEN-VALUE IN FRAME f-item) NO-ERROR.
    ASSIGN dValor = DECIMAL(Filmes.ValFilme:SCREEN-VALUE IN FRAME f-item) NO-ERROR.
    
    IF iQtd > 0 AND dValor > 0 THEN
        DISPLAY iQtd * dValor @ Aluguel_filmes.ValTotal WITH FRAME f-item.
    ELSE
        DISPLAY 0 @ Aluguel_filmes.ValTotal WITH FRAME f-item.
END PROCEDURE.

PROCEDURE piCalculaTotalAluguel:
    DEFINE VARIABLE dTotal AS DECIMAL NO-UNDO INITIAL 0.
    
    IF iAluguelAtualGlobal > 0 THEN DO:

        FOR EACH bufItensWork WHERE bufItensWork.CodAluguel = iAluguelAtualGlobal NO-LOCK:
            ASSIGN dTotal = dTotal + bufItensWork.ValTotal.
        END.

        FIND bufAlugueisWork WHERE bufAlugueisWork.CodAluguel = iAluguelAtualGlobal EXCLUSIVE-LOCK NO-ERROR.
        IF AVAILABLE bufAlugueisWork THEN DO:
            ASSIGN bufAlugueisWork.ValAluguel = dTotal.
        END.

        DISPLAY dTotal @ Alugueis.ValAluguel WITH FRAME f-alugueis NO-ERROR.
    END.
END PROCEDURE.

PROCEDURE piProximoCodigoItemSeguro:
    DEFINE INPUT PARAMETER pCodAluguel AS INTEGER NO-UNDO.
    DEFINE OUTPUT PARAMETER pCodigo AS INTEGER NO-UNDO.
    DEFINE VARIABLE iMaior AS INTEGER NO-UNDO INITIAL 0.
    DEFINE VARIABLE iTentativa AS INTEGER NO-UNDO.
    DEFINE VARIABLE lFound AS LOGICAL NO-UNDO.
    
    FOR EACH bufItensWork WHERE bufItensWork.CodAluguel = pCodAluguel NO-LOCK
        BY bufItensWork.CodItem DESCENDING:
        ASSIGN iMaior = bufItensWork.CodItem.
        LEAVE.
    END.
    
    ASSIGN iTentativa = iMaior + 1.
    
    REPEAT:
        FIND FIRST bufItensWork WHERE bufItensWork.CodAluguel = pCodAluguel 
                                   AND bufItensWork.CodItem = iTentativa 
                                   NO-LOCK NO-ERROR.
        
        IF NOT AVAILABLE bufItensWork THEN DO:

            ASSIGN pCodigo = iTentativa
                   lFound = TRUE.
            LEAVE.
        END.
        ELSE DO:

            ASSIGN iTentativa = iTentativa + 1.
        END.
        
        IF iTentativa > (iMaior + 100) THEN DO:
            MESSAGE "ERRO CRITICO: Sistema nao conseguiu gerar codigo de item!" SKIP
                    "Aluguel:" pCodAluguel SKIP
                    "Ultimo código tentado:" iTentativa
                    VIEW-AS ALERT-BOX ERROR.
            ASSIGN pCodigo = 99999.  
            LEAVE.
        END.
    END.
    
    IF NOT lFound OR pCodigo = 0 OR pCodigo = ? THEN DO:
        ASSIGN pCodigo = 1.
    END.
    
END PROCEDURE.

PROCEDURE piListaFilmes:
    DEFINE VARIABLE cLista AS CHARACTER NO-UNDO.
    
    cLista = "Filmes Disponiveis:" + CHR(10) + CHR(10).
    FOR EACH bufFilmesWork NO-LOCK BY bufFilmesWork.CodFilme:
        cLista = cLista + STRING(bufFilmesWork.CodFilme, ">>>>9") + " - " + 
                 bufFilmesWork.NomFilme + " - R$ " + 
                 STRING(bufFilmesWork.ValFilme, ">>>>>>>9.99") + CHR(10).
    END.
    
    cLista = cLista + CHR(10) + "Digite o codigo do filme desejado:".
    
    MESSAGE cLista VIEW-AS ALERT-BOX INFORMATION TITLE "Lista de Filmes".
END PROCEDURE.

PROCEDURE piExportar:
    DEFINE VARIABLE cArqCSV AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cArqJSON AS CHARACTER NO-UNDO.
    DEFINE VARIABLE aAlugueis AS JsonArray NO-UNDO.
    DEFINE VARIABLE oAluguel AS JsonObject NO-UNDO.
    DEFINE VARIABLE aItens AS JsonArray NO-UNDO.
    DEFINE VARIABLE oItem AS JsonObject NO-UNDO.
    DEFINE VARIABLE iTotalAlugueis AS INTEGER NO-UNDO.
    DEFINE VARIABLE iTotalItens AS INTEGER NO-UNDO.
    
    ASSIGN cArqCSV = "c:\dados\alugueis.csv"
           cArqJSON = "c:\dados\alugueis.json".
    
    FOR EACH bufAlugueisWork NO-LOCK:
        iTotalAlugueis = iTotalAlugueis + 1.
        FOR EACH bufItensWork WHERE bufItensWork.CodAluguel = bufAlugueisWork.CodAluguel NO-LOCK:
            iTotalItens = iTotalItens + 1.
        END.
    END.
    
    /* Verifica se o diretório existe */
    FILE-INFO:FILE-NAME = "c:\dados".
    IF FILE-INFO:FULL-PATHNAME = ? THEN DO:
        MESSAGE "Diretorio c:\dados nao existe!" SKIP
                "Criando diretório..." VIEW-AS ALERT-BOX WARNING.
        OS-CREATE-DIR "c:\dados".
    END.
    
    OUTPUT TO VALUE(cArqCSV).
    PUT UNFORMATTED "CodAluguel;CodCliente;Cliente;Endereco;Cidade;Data;Total;Observacao" SKIP.
    FOR EACH bufAlugueisWork NO-LOCK,
        FIRST bufClientesWork WHERE bufClientesWork.CodCliente = bufAlugueisWork.CodCliente NO-LOCK:
        
        FIND FIRST bufCidadesWork WHERE bufCidadesWork.CodCidade = bufClientesWork.CodCidade NO-LOCK NO-ERROR.
        
        PUT UNFORMATTED 
            bufAlugueisWork.CodAluguel ";"
            bufAlugueisWork.CodCliente ";"
            bufClientesWork.NomCliente ";"
            bufClientesWork.CodEndereco ";"
            (IF AVAILABLE bufCidadesWork THEN bufCidadesWork.NomCidade ELSE "CIDADE INEXISTENTE") ";"
            bufAlugueisWork.DatAluguel ";"
            bufAlugueisWork.ValAluguel ";"
            bufAlugueisWork.Observacao SKIP.
    END.
    OUTPUT CLOSE.
    
    aAlugueis = NEW JsonArray().
    FOR EACH bufAlugueisWork NO-LOCK,
        FIRST bufClientesWork WHERE bufClientesWork.CodCliente = bufAlugueisWork.CodCliente NO-LOCK:
        
        FIND FIRST bufCidadesWork WHERE bufCidadesWork.CodCidade = bufClientesWork.CodCidade NO-LOCK NO-ERROR.
        
        oAluguel = NEW JsonObject().
        oAluguel:add("codigo", bufAlugueisWork.CodAluguel).
        oAluguel:add("codCliente", bufAlugueisWork.CodCliente).
        oAluguel:add("cliente", bufClientesWork.NomCliente).
        oAluguel:add("endereco", bufClientesWork.CodEndereco).
        oAluguel:add("cidade", IF AVAILABLE bufCidadesWork THEN bufCidadesWork.NomCidade ELSE "CIDADE INEXISTENTE").
        oAluguel:add("data", STRING(bufAlugueisWork.DatAluguel)).
        oAluguel:add("total", bufAlugueisWork.ValAluguel).
        oAluguel:add("observacao", bufAlugueisWork.Observacao).
        
        aItens = NEW JsonArray().
        FOR EACH bufItensWork WHERE bufItensWork.CodAluguel = bufAlugueisWork.CodAluguel NO-LOCK,
            FIRST bufFilmesWork WHERE bufFilmesWork.CodFilme = bufItensWork.CodFilme NO-LOCK:
            oItem = NEW JsonObject().
            oItem:add("item", bufItensWork.CodItem).
            oItem:add("codFilme", bufItensWork.CodFilme).
            oItem:add("filme", bufFilmesWork.NomFilme).
            oItem:add("quantidade", bufItensWork.NumQuantidade).
            oItem:add("valorUnitario", bufFilmesWork.ValFilme).
            oItem:add("valorTotal", bufItensWork.ValTotal).
            aItens:add(oItem).
        END.
        oAluguel:add("filmes", aItens).
        aAlugueis:add(oAluguel).
    END.
    
    /* Salva o JSON */
    aAlugueis:WriteFile(INPUT cArqJSON, INPUT YES, INPUT "utf-8") NO-ERROR.
    
    MESSAGE "EXPORTACAO CONCLUIDA COM SUCESSO!" SKIP(1)
            "Arquivos gerados:" SKIP
            "- CSV: " cArqCSV SKIP 
            "- JSON: " cArqJSON SKIP(1)
            "Totais exportados:" SKIP
            "- Alugueis: " iTotalAlugueis SKIP
            "- Filmes: " iTotalItens
            VIEW-AS ALERT-BOX INFORMATION TITLE "Exportacao".
            
END PROCEDURE.
