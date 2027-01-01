-- Percorsi di abilita' ed effetti del gioco da dare alla nemesi, per contromisura.
-- Vuoti finche' non li troviamo nel dump: la mod non prova nomi inventati.
-- Formato: '/Game/.../GE_Nome.GE_Nome_C'
return {
    corazza = { effetti = {}, abilita = {} },
    fumogeni = { effetti = {}, abilita = {} },
    contrattacco = { effetti = {}, abilita = {} },
    guardie = { effetti = {}, abilita = {} },
    congegno = { effetti = {}, abilita = {} },
    arma_unica = '',       -- oggetto consegnato alla morte definitiva
    classe_recluta = '',   -- vuoto = stessa classe di un membro del tuo roster
}
