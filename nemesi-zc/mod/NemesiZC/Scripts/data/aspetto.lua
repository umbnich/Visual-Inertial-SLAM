-- Aspetto della nemesi. La mod usa solo colori e parametri che il gioco ha davvero su quel nemico:
-- le parole qui sotto servono a riconoscerli, e sono ipotesi da correggere con nemesi.log (Ctrl+Maiusc+F9).
return {
    statura = { 1.0, 1.04, 1.08 },   -- per grado; solo il modello, non l'ingombro in gioco
    colori = {
        ruggine = { R = 0.28, G = 0.09, B = 0.03, A = 1 }, osso = { R = 0.60, G = 0.53, B = 0.40, A = 1 },
        sangue = { R = 0.25, G = 0.01, B = 0.01, A = 1 }, ottone = { R = 0.42, G = 0.27, B = 0.06, A = 1 },
        cenere = { R = 0.05, G = 0.05, B = 0.05, A = 1 },
    },
    -- Parti del corpo da non ricolorare.
    escludi = { 'skin', 'face', 'head', 'hair', 'eye', 'brow', 'beard', 'teeth', 'tattoo', 'makeup', 'lens', 'glass' },
    -- Parametri che possono mostrare sporco, usura e danni. Salgono a ogni sconfitta, e di piu' se combaciano con l'attacco.
    segni = { 'dirt', 'grime', 'wear', 'damage', 'scratch', 'burn', 'scorch', 'soot', 'blood', 'scar', 'wound' },
    segni_per_attacco = {
        esplosivo = { 'burn', 'scorch', 'soot', 'damage' }, cecchino = { 'damage', 'blood', 'wound' },
        corpo_a_corpo = { 'scratch', 'scar', 'blood' }, fiancheggiamento = { 'wear', 'damage' },
        forza = { 'damage', 'wear' }, fuoco = { 'burn', 'scorch', 'damage' }, sconosciuto = {},
    },
    forza_segni = 0.35,   -- per ogni sconfitta subita, fino a 1
}
