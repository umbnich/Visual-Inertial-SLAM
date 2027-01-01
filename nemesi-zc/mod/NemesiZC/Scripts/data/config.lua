-- Impostazioni della mod. Salva in UTF-8 e riavvia il gioco dopo ogni modifica.
return {
    -- Quanto della mod e' acceso. Alza di uno solo quando il livello precedente funziona.
    -- 2 = solo registro   3 = ritorno con la corazza   4 = tutte le contromisure
    -- 5 = dialoghi        6 = reclutamento e tradimento (cambia il roster della campagna)
    fase = 2,
    -- Chiede al gioco se il bersaglio era fiancheggiato. Da accendere dopo una prova riuscita senza.
    sonda_fiancheggiamento = false,
    -- Colori, segni e statura della nemesi, dalla fase 3. Da accendere se Ctrl+Maiusc+F9 funziona.
    aspetto = false,
    errori_massimi = 5,
    -- Tasti delle scelte nei dialoghi. Nomi validi: tabella Key di UE4SS.
    tasti_scelta = { 'F1', 'F2', 'F3', 'F4' },
    -- Comandi di prova, insieme a Ctrl+Maiusc.
    tasti_prova = { crea = 'F5', grado = 'F6', dialogo = 'F7', stato = 'F8', aspetto = 'F9' },
}
