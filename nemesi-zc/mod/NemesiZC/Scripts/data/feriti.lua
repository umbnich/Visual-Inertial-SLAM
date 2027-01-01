-- Chi cade e viene rianimato resta "ferito" fino alla fine della missione.
return {
    passo_solo = 0.5,           -- quota di movimento se nessuno lo aiuta
    passo_accompagnato = 0.75,  -- con un compagno illeso accanto a inizio turno
    distanza_aiuto = 300,       -- in unita' del gioco: di norma 100 = 1 metro
    titolo = '{nome} · Ferita grave',
    -- {nome}
    rialzato = {
        "Sta in piedi per orgoglio, non per forza. Non farlo restare indietro.",
        "«Cammino. Non chiedermi altro.»",
        "«Se rallento, non aspettatemi.» Aspettatelo.",
        "Il sangue segna la strada. Almeno sapete da dove siete venuti.",
    },
    effetto = 'Non può attaccare. Movimento ridotto. Un compagno accanto lo aiuta.',
    effetto_parziale = 'Movimento ridotto. Un compagno accanto lo aiuta.',
}
