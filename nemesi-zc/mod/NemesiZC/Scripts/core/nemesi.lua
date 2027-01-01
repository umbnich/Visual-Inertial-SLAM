-- Regole del sistema Nemesi. Lua puro: nessuna dipendenza dal gioco.
local caso = require('core.caso')
local N = {}

local function contiene(l, v) for _, x in ipairs(l) do if x == v then return true end end return false end
local function limita(v) return math.max(0, math.min(5, v)) end

function N.crea(D)
    local R, K = D.regole, {}

    function K.nuovo(seme)
        return { versione = 1, seme = caso.seme_valido(seme), missioni = 0, senza_nemesi = 0, prossimo_id = 1,
            informazioni = false, reclute = {}, premi = {}, storia = {} }
    end

    function K.grado(n) return math.min(3, n.sconfitte + 1) end
    function K.nome_grado(n) return R.gradi[K.grado(n)] end

    -- Il Rispetto sale al massimo di R.rispetto_max_per_scontro per incontro: il reclutamento richiede tempo.
    function K.cambia(n, rispetto, rancore)
        rispetto, rancore = rispetto or 0, rancore or 0
        if rispetto > 0 then
            rispetto = math.min(rispetto, math.max(0, R.rispetto_max_per_scontro - (n.rispetto_scontro or 0)))
            n.rispetto_scontro = (n.rispetto_scontro or 0) + rispetto
        end
        n.rispetto = limita(n.rispetto + rispetto)
        n.rancore = limita(n.rancore + rancore)
    end

    local function aggiungi_contromisura(s, n, attacco)
        local scelta = R.contromisura_per_attacco[attacco]
        if not scelta or contiene(n.contromisure, scelta) then
            local libere = {}
            for _, c in ipairs(R.ordine_contromisure) do
                if not contiene(n.contromisure, c) then libere[#libere + 1] = c end
            end
            scelta = #libere > 0 and caso.uno_di(s, libere) or nil
        end
        if scelta then n.contromisure[#n.contromisure + 1] = scelta end
        return scelta
    end

    local function rivela_debolezza(s, n)
        local ignote = {}
        for _, c in ipairs(n.contromisure) do
            if not contiene(n.debolezze, c) then ignote[#ignote + 1] = c end
        end
        if #ignote == 0 then return nil end
        local c = caso.uno_di(s, ignote)
        n.debolezze[#n.debolezze + 1] = c
        return c
    end

    local function programma(s, n)
        n.ritorno = s.missioni + caso.intero(s, R.ritorno_min, R.ritorno_max)
    end

    function K.idonea(v)
        return (v.categoria == 'ufficiale' or v.categoria == 'elite') and v.autore == 'giocatore' and v.nemico == true
    end

    function K.probabilita(s, v)
        if s.senza_nemesi >= R.missioni_garanzia then return 1 end
        local p = R.probabilita_base
        if v.ultimo then p = p + R.bonus_ultimo end
        if v.mai_colpito then p = p + R.bonus_mai_colpito end
        return math.min(1, p)
    end

    function K.genera(s, v)
        local nome
        local usati = {}
        for _, h in ipairs(s.storia) do usati[h.nome] = true end
        for _, r in ipairs(s.reclute) do usati[r.nome] = true end
        for _ = 1, 30 do
            nome = caso.uno_di(s, D.nomi.nomi) .. ' ' .. caso.uno_di(s, D.nomi.soprannomi)
            if not usati[nome] then break end
        end
        local att = D.nomi.cicatrici[v.attacco] and v.attacco or 'sconosciuto'
        local n = { id = s.prossimo_id, nome = nome, origine = v.classe or '', categoria = v.categoria,
            tratto = caso.uno_di(s, D.nomi.tratti).id, cicatrice = caso.uno_di(s, D.nomi.cicatrici[att]),
            attacco = att, attacchi = { att }, sconfitte = 0, contromisure = {}, debolezze = {},
            rispetto = 0, rancore = R.rancore_iniziale, rispetto_scontro = 0, memoria = { operativo = v.operativo } }
        for _, t in ipairs(D.nomi.tratti) do
            if t.id == n.tratto then
                n.rispetto, n.rancore = limita(n.rispetto + (t.rispetto or 0)), limita(n.rancore + (t.rancore or 0))
            end
        end
        if v.mai_colpito or v.ultimo then n.rancore = limita(n.rancore + 1) end
        s.prossimo_id = s.prossimo_id + 1
        n.motto = caso.uno_di(s, D.dialoghi.voci[n.tratto].motti)   -- resta suo per sempre
        n.colore = caso.uno_di(s, D.nomi.colori)
        aggiungi_contromisura(s, n, att)
        if s.informazioni then rivela_debolezza(s, n); s.informazioni = false end
        programma(s, n)
        s.nemesi, s.senza_nemesi = n, 0
        return n
    end

    -- Da chiamare a inizio missione: dice chi deve comparire.
    function K.inizio_missione(s, info)
        local r = { ritorna = false }
        if info and info.storia and not R.ritorna_in_missioni_di_trama then return r end
        r.ritorna = s.nemesi ~= nil and s.missioni + 1 >= s.nemesi.ritorno
        if not s.nemesi then
            for _, c in ipairs(s.reclute) do if c.tradimento_pronto then r.traditore = c; break end end
        end
        return r
    end

    local function congeda(s, n, esito, ev)
        s.storia[#s.storia + 1] = { nome = n.nome, esito = esito, missione = s.missioni }
        s.nemesi = nil
        ev[#ev + 1] = { tipo = esito, nemesi = n }
    end

    function K.scelte_resa(n)
        local r = { 'uccidi', 'lascia', 'interroga' }
        if n.rispetto >= R.rispetto_reclutamento and not n.traditrice then r[4] = 'recluta' end
        return r
    end
    function K.resa_possibile(n) return n.sconfitte + 1 >= R.scontro_finale end

    local function risolvi_scontro(s, n, sc, ev)
        for _ = 1, sc.ha_abbattuto or 0 do K.cambia(n, 0, R.effetti.ha_abbattuto_operativo) end
        -- Cosa ricordera' la prossima volta.
        n.memoria = { operativo = sc.sconfitta and sc.operativo or nil, caduto = sc.caduto, sfuggita = not sc.sconfitta or nil }
        if not sc.sconfitta then
            n.rispetto_scontro = 0
            programma(s, n)
            ev[#ev + 1] = { tipo = 'sfuggita', nemesi = n }
            return
        end
        local e = R.effetti[sc.attacco]
        if e then K.cambia(n, e.rispetto, e.rancore) end
        if sc.mai_colpito then K.cambia(n, 0, R.effetti.umiliazione) end
        if K.resa_possibile(n) then
            local scelta = sc.scelta or 'uccidi'
            if not contiene(K.scelte_resa(n), scelta) then scelta = 'uccidi' end
            n.sconfitte = n.sconfitte + 1
            if scelta == 'uccidi' then
                local arma = { nome = (D.nomi.armi[sc.attacco] or D.nomi.armi.sconosciuto):gsub('{nome}', n.nome), di = n.nome }
                s.premi[#s.premi + 1] = arma
                congeda(s, n, 'uccisa', ev); ev[#ev].arma = arma
            elseif scelta == 'lascia' then congeda(s, n, 'liberata', ev)
            elseif scelta == 'interroga' then s.informazioni = true; congeda(s, n, 'interrogata', ev)
            else
                n.arrivo = s.missioni + caso.intero(s, R.arrivo_recluta_min, R.arrivo_recluta_max)
                n.indizi, n.arrivata, n.tradimento_pronto = 0, false, false
                s.reclute[#s.reclute + 1] = n
                congeda(s, n, 'reclutata', ev)
            end
            return
        end
        n.sconfitte = n.sconfitte + 1
        n.attacco = D.nomi.cicatrici[sc.attacco] and sc.attacco or 'sconosciuto'
        n.attacchi[#n.attacchi + 1] = n.attacco
        n.cicatrice = caso.uno_di(s, D.nomi.cicatrici[n.attacco])
        local deb = rivela_debolezza(s, n)
        local con = aggiungi_contromisura(s, n, n.attacco)
        deb = deb or rivela_debolezza(s, n)   -- se era gia' nota da un interrogatorio
        n.rispetto_scontro = 0
        programma(s, n)
        ev[#ev + 1] = { tipo = 'promossa', nemesi = n, debolezza = deb, contromisura = con }
    end

    local function aggiorna_reclute(s, morte, ev)
        for i = #s.reclute, 1, -1 do
            local c = s.reclute[i]
            if contiene(morte, c.nome) then
                table.remove(s.reclute, i)
                ev[#ev + 1] = { tipo = 'recluta_morta', nemesi = c }
            elseif not c.arrivata then
                if s.missioni >= c.arrivo and not c.in_arrivo then
                    c.in_arrivo = true
                    ev[#ev + 1] = { tipo = 'recluta_in_arrivo', nemesi = c }
                end
            elseif c.rancore >= R.rancore_tradimento then
                -- Prima gli indizi, poi il tradimento: mai nella stessa missione.
                if c.indizi >= R.indizi_minimi then
                    if not c.tradimento_pronto and caso.numero(s) < R.probabilita_tradimento then c.tradimento_pronto = true end
                elseif caso.numero(s) < R.probabilita_indizio then
                    c.indizi = c.indizi + 1
                    ev[#ev + 1] = { tipo = 'indizio', nemesi = c, numero = c.indizi }
                end
            else c.tradimento_pronto = false end
        end
    end

    function K.recluta_arrivata(c) c.arrivata = true end

    -- La recluta si rivolta: diventa la nemesi attiva, al grado massimo e senza seconda possibilità.
    function K.tradisci(s, nome)
        if s.nemesi then return nil end
        for i, c in ipairs(s.reclute) do
            if c.nome == nome and c.tradimento_pronto and c.rancore >= R.rancore_tradimento and c.indizi >= R.indizi_minimi then
                table.remove(s.reclute, i)
                c.traditrice, c.sconfitte, c.ritorno, c.rispetto_scontro = true, R.scontro_finale - 1, s.missioni + 1, 0
                c.memoria = { tradimento = true }
                s.nemesi = c
                return c
            end
        end
    end

    -- Unico punto che fa avanzare la campagna. rapporto: vittime, scontro, reclute_morte.
    function K.fine_missione(s, rapporto)
        local ev = {}
        s.missioni = s.missioni + 1
        local aveva = s.nemesi ~= nil
        if aveva and rapporto.scontro then risolvi_scontro(s, s.nemesi, rapporto.scontro, ev) end
        aggiorna_reclute(s, rapporto.reclute_morte or {}, ev)
        if not aveva then
            for _, v in ipairs(rapporto.vittime or {}) do
                if K.idonea(v) and caso.numero(s) < K.probabilita(s, v) then
                    ev[#ev + 1] = { tipo = 'nata', nemesi = K.genera(s, v) }
                    break
                end
            end
            if not s.nemesi then s.senza_nemesi = s.senza_nemesi + 1 end
        end
        return ev
    end

    -- Intensità 0-1 di ogni contromisura: una debolezza nota la dimezza.
    function K.intensita(n, c)
        if not contiene(n.contromisure, c) then return 0 end
        return contiene(n.debolezze, c) and R.attenuazione_debolezza or 1
    end

    -- Solo per i comandi di prova.
    function K.imposta_grado(s, n, grado)
        n.sconfitte = math.max(1, math.min(3, grado)) - 1
        while #n.contromisure > grado do table.remove(n.contromisure) end
        while #n.contromisure < grado do aggiungi_contromisura(s, n, 'sconosciuto') end
        for i = #n.debolezze, 1, -1 do
            if not contiene(n.contromisure, n.debolezze[i]) then table.remove(n.debolezze, i) end
        end
    end
    return K
end
return N
