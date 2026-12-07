DEFINE TEMP-TABLE tt-param NO-UNDO                                                             
    FIELD cod-emitente                      LIKE cont-emit.cod-emitente                                
    FIELD sequencia                         LIKE cont-emit.sequencia
    FIELD nome                              LIKE cont-emit.nome       
    FIELD cargo                             LIKE cont-emit.cargo
    FIELD area                              LIKE cont-emit.area
    FIELD char-2                            LIKE cont-emit.char-2    
    FIELD registro-atual                    AS INTEGER
    FIELD qtd-paginas                       AS INTEGER
    FIELD prox-pagina                       AS LOGICAL
    FIELD buscar-texto                      AS CHARACTER.
    
DEFINE TEMP-TABLE tt-cont-emit LIKE cont-emit
    FIELD r-rowid  as ROWID.
            
DEFINE TEMP-TABLE tt-api-contato            NO-UNDO                                                 SERIALIZE-NAME "contatos"     
    FIELD cod-emitente                      LIKE cont-emit.cod-emitente                             SERIALIZE-NAME "emitente" 
    FIELD sequencia                         LIKE cont-emit.sequencia                                SERIALIZE-NAME "sequencia"
    FIELD nome                              LIKE cont-emit.nome                                     SERIALIZE-NAME "nome"  
    FIELD cargo                             LIKE cont-emit.cargo                                    SERIALIZE-NAME "cargo"
    FIELD area                              LIKE cont-emit.area                                     SERIALIZE-NAME "area"
    FIELD char-2                            LIKE cont-emit.char-2                                   SERIALIZE-NAME "cgc"
    FIELD telefone                          LIKE cont-emit.telefone                                 SERIALIZE-NAME "telefone"
    FIELD ramal                             LIKE cont-emit.ramal                                    SERIALIZE-NAME "ramalTelefone"
    FIELD telefax                           LIKE cont-emit.telefax                                  SERIALIZE-NAME "telefax"    
    FIELD ramal-fax                         LIKE cont-emit.ramal-fax                                SERIALIZE-NAME "ramalTelefax"    
    FIELD e-mail                            LIKE cont-emit.e-mail                                   SERIALIZE-NAME "email"        
    FIELD observacao                        LIKE cont-emit.observacao                               SERIALIZE-NAME "observacao"
    FIELD int-1                             LIKE cont-emit.int-1                                    SERIALIZE-NAME "codAplicacao"                        
    FIELD des-aplicacao                     AS CHARACTER                                            SERIALIZE-NAME "desAplicacao"    
    FIELD r-recid                           AS RECID                                                SERIALIZE-NAME "id".


