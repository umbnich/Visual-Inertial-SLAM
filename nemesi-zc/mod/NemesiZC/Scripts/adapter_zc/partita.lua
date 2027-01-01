-- Segue la missione in corso e traduce gli eventi del gioco per core/.
-- Lo stato vero cambia solo a missione conclusa: uscire o ricaricare prima non lascia tracce.
local G, H = require('adapter_zc.gioco'), require('core.cronologia')
local P = {}
local SCONFITTA, SUCCESSO = 3, 2
function P.crea(x)   -- x: D, K, V, log, dopo, archivio, finestra, contromisure, reclute, viva
    local D, K, V, log, fase = x.D, x.K, x.V, x.log, x.D.config.fase
    local X = { m = nil, s = nil, finita = nil, prova = nil }

    local function seme() return os.time() + math.floor((os.clock() * 1000) % 1000) end
    local function nuovo() return K.nuovo(seme()) end
    local function apri_campagna(c, missione)
        if not c.id then return nil end
        local a = x.archivio.carica(c.id, nuovo)
        if H.allinea(a, c.turno, missione) then log('Salvataggio precedente ricaricato: nemesi riportata a quel momento') end
        return a
    end

    function X.missione(m)
        if not G.valido(m) or (G.percorso(m) or ''):find('Default__', 1, true) then return end
        -- Siamo dentro una costruzione: qui si annota soltanto, il resto lo fa battito().
        X.m, X.cambiata = m, true
    end

    local function inventario(m)
        local nemici = G.nemici(m)
        log('INVENTARIO NEMICI:', #nemici)
        for i = 1, math.min(#nemici, 20) do
            local a = nemici[i]; local cat, parola, tag = G.categoria(a, D.ranghi); local v, max = G.vita(a)
            log(' -', G.classe(a), '| nome', G.nome(a), '| categoria', cat, parola or '-', '| vita', v, max, '| tag', table.concat(tag, ','))
            log('   abilita:', table.concat(G.abilita(a), ', '))
        end
    end

    local concludi
    local function inizia(m)
        -- Una resa rimasta senza risposta si chiude qui, prima di rileggere la campagna.
        local vecchia = X.in_sospeso; X.in_sospeso = nil
        if vecchia and not vecchia.conclusa then vecchia.nem.scelta = vecchia.nem.scelta or 'uccidi'; concludi(vecchia) end
        local c = G.campagna()
        local s = { vittime = {}, visti = {}, colpitori = {}, c = c, reclute_morte = {}, tentativi = 0, prossimo = 0, eventi = 0 }
        X.s = s
        log('MISSIONE INIZIATA | campagna', c.id, '| altre attive', c.altre, '| turno', c.turno, '| missione', c.missione,
            '| squadra', G.squadra_giocatore(m))
        if fase < 3 then return end
        s.a = apri_campagna(c, c.missione)
        if not s.a then log('ATTENZIONE: campagna non riconosciuta, in questa missione la nemesi non agisce'); return end
        s.stato = H.copia(s.a.stato)
        local r = K.inizio_missione(s.stato)
        s.atteso = r.ritorna
        s.traditore = fase >= 6 and r.traditore or nil
        if s.atteso then log('La nemesi torna in questa missione:', s.stato.nemesi.nome) end
        if fase >= 6 then
            for _, a in ipairs(#s.stato.reclute > 0 and G.alleati(m) or {}) do
                for _, n in ipairs(s.stato.reclute) do if n.arrivata and G.nome(a) == n.nome then x.reclute.prepara(n, a) end end
            end
        end
    end

    local function parla(s, n, momento, fatto)
        if fase < 5 then return end
        local d = V.apri(s.stato, n, momento)
        if fase < 6 then for i = #d.scelte, 1, -1 do if d.scelte[i].id == 'recluta' then table.remove(d.scelte, i) end end end
        x.finestra.apri(d, function(i)
            local c = i and V.scegli(n, d, i)
            if c then log('SCELTA', momento, c.id, '| rispetto', n.rispetto, '| rancore', n.rancore) end
            if fatto then fatto(c and c.id) end
        end)
    end

    local function annuncia(s, n, tipo)
        if fase >= 5 then x.finestra.apri(V.annuncio(s.stato, n, tipo), function() end) end
    end

    local function insedia(s, n, attore)
        s.nem = { n = n, attore = attore, percorso = G.percorso(attore), ha_abbattuto = 0 }
        s.atteso = false
        n.abilita = G.abilita(attore)   -- le conserva se un giorno verra' reclutata
        log('NEMESI IN CAMPO:', n.nome, K.nome_grado(n), '|', s.nem.percorso, '| nome applicato', G.imposta_nome(attore, n.nome))
        x.contromisure.applica(n, attore, K, fase < 4)
        if fase >= 4 then
            local quanti, quota = 0, D.contromisure.guardie.vita_guardie
            local g = K.intensita(n, 'guardie')
            if g > 0 then quanti = math.ceil(D.contromisure.guardie.numero * g) end
            if K.grado(n) == 3 then quanti = quanti + D.contromisure.squadra.numero end
            if quanti > 0 then x.contromisure.scorta(n, attore, G.nemici(X.m), quanti, quota) end
        end
        if D.config.aspetto then x.aspetto.applica(n, attore) end
        annuncia(s, n, 'motto')
        parla(s, n, 'ritorno')
    end

    local function colloca(m, s)
        s.tentativi, s.prossimo = s.tentativi + 1, os.time() + 3
        local scelto, punti = nil, -1
        for _, a in ipairs(G.nemici(m)) do
            local cat = G.categoria(a, D.ranghi)
            if cat ~= 'boss' and cat ~= 'trama' then
                local _, max = G.vita(a); local p = (cat == 'comune' and 0 or 1e6) + (max or 0)
                if p > punti then scelto, punti = a, p end
            end
        end
        if scelto then insedia(s, s.stato.nemesi, scelto)
        elseif s.tentativi >= 5 then s.atteso = false; log('Nessun nemico adatto: la nemesi tornera in un\'altra missione') end
    end

    local function tradimento(m, s)
        local t = s.traditore; s.traditore = nil
        for _, a in ipairs(G.alleati(m)) do
            if G.nome(a) == t.nome then
                if x.reclute.tradisci(a) then
                    local n = K.tradisci(s.stato, t.nome)
                    if n then insedia(s, n, a) end
                end
                return
            end
        end
        log('La recluta', t.nome, 'non e in missione: il tradimento aspetta')
    end

    local DICE = {
        nata = function(e) return 'NUOVA NEMESI ' .. e.nemesi.nome .. ' | ' .. e.nemesi.cicatrice .. ' | ritorno dalla missione ' .. e.nemesi.ritorno end,
        promossa = function(e) return 'PROMOSSA ' .. e.nemesi.nome .. ' a ' .. K.nome_grado(e.nemesi) .. ' | debolezza: ' ..
            (e.debolezza and D.contromisure[e.debolezza].debolezza or '-') end,
        uccisa = function(e) return 'UCCISA ' .. e.nemesi.nome .. ' | arma: ' .. e.arma.nome end,
    }

    function X.alla_base()
        if fase < 5 or X.s then return end
        local c = G.campagna(); local a = apri_campagna(c); if not a then return end
        local cambiato = false
        for _, n in ipairs(a.stato.reclute) do
            if fase >= 6 and n.in_arrivo and not n.arrivata and x.reclute.crea_recluta(n) then K.recluta_arrivata(n); cambiato = true end
        end
        local arma = D.effetti_gioco.arma_unica
        for _, p in ipairs(a.stato.premi) do
            if arma ~= '' and not p.data and x.contromisure.consegna(arma) then p.data = true; cambiato = true; log('Consegnata:', p.nome) end
        end
        if cambiato then x.archivio.salva(c.id, a) end
    end

    function concludi(s)
        if s.conclusa then return end
        s.conclusa = true
        if not s.stato then return end
        for i, v in ipairs(s.vittime) do v.ultimo = i == #s.vittime end
        local sc = s.nem and { sconfitta = s.nem.sconfitta == true, attacco = s.nem.attacco, scelta = s.nem.scelta,
            mai_colpito = s.nem.sconfitta and not s.colpitori[s.nem.percorso], ha_abbattuto = s.nem.ha_abbattuto,
            operativo = s.nem.operativo, caduto = s.nem.caduto } or nil
        local ev = K.fine_missione(s.stato, { vittime = s.vittime, scontro = sc, reclute_morte = s.reclute_morte })
        H.concludi(s.a, s.c.turno, s.c.missione, s.stato)
        log('Campagna salvata:', x.archivio.salva(s.c.id, s.a))
        local base = false
        for _, e in ipairs(ev) do
            log('EVENTO', DICE[e.tipo] and DICE[e.tipo](e) or (e.tipo .. ' ' .. e.nemesi.nome))
            if e.tipo == 'indizio' then
                x.dopo(12000, function() parla({ stato = s.a.stato }, e.nemesi, 'indizio', function() x.archivio.salva(s.c.id, s.a) end) end)
            elseif e.tipo == 'recluta_in_arrivo' or e.tipo == 'uccisa' then base = true end
        end
        if base then x.dopo(30000, X.alla_base) end
    end

    -- La scelta finale decide l'esito: se la finestra salta (cambio mappa) la riapre, al massimo tre volte.
    local function chiedi_resa(s, volta)
        s.attesa_resa = true
        parla(s, s.nem.n, 'resa', function(id)
            if not s.da_concludere and X.s ~= s then return end   -- missione abbandonata
            if not id and volta < 3 and x.viva() then x.dopo(8000, function() chiedi_resa(s, volta + 1) end); return end
            if not x.viva() then return end
            s.nem.scelta, s.attesa_resa = id or 'uccidi', false
            if s.da_concludere then concludi(s) end
        end)
    end

    local function finisci(esito)
        local s = X.s; X.s, X.finita = nil, G.percorso(X.m)
        x.feriti.fine()
        log('MISSIONE FINITA |', esito, '| nemici sconfitti', #s.vittime, '| eventi ricevuti', s.eventi)
        if s.eventi == 0 then log('ATTENZIONE: nessun evento di combattimento ricevuto. Mandami questo registro.') end
        s.da_concludere = true
        if s.attesa_resa then X.in_sospeso = s else concludi(s) end
    end

    function X.battito()
        local m = X.m
        if X.cambiata then
            X.cambiata, X.finita = false, nil
            x.feriti.fine()
            if X.s then log('Nuova missione caricata: la precedente non lascia tracce'); X.s = nil end
            x.finestra.chiudi()   -- il cambio mappa toglie le finestre: chi aspetta una scelta la richiedera'
        end
        if not G.valido(m) then
            if X.s then log('Missione interrotta: nessuna modifica salvata'); X.s = nil end
            if m then x.finestra.chiudi(); x.feriti.fine() end
            X.m, X.finita = nil, nil
            return
        end
        local st = tonumber(m.MissionStatus)
        if not X.s then
            if st == 1 and m.bIsMissionActorReady == true and m.bIsMissionEnding ~= true and X.finita ~= G.percorso(m) then inizia(m) end
            return
        end
        if st == SUCCESSO or st == SCONFITTA then return finisci(st == SUCCESSO and 'riuscita' or 'fallita') end
        if m.bIsCurrentlyInEncounter == true then
            local s = X.s
            if D.config.feriti then x.feriti.battito(m) end
            if not s.inventario then s.inventario = true; inventario(m) end
            if s.traditore then tradimento(m, s) end
            if s.atteso and os.time() >= s.prossimo then colloca(m, s) end
        end
    end

    function X.turno(squadra)
        if X.s and G.percorso(squadra) == G.squadra_giocatore(X.m) then x.feriti.turno() end
    end

    function X.danno(e)
        local s = X.s; if not s then return end
        s.eventi = s.eventi + 1
        local mia = G.squadra_giocatore(X.m); local b, i = e.Target, e.Instigator
        if G.valido(i) and mia and G.squadra(b) == mia and G.squadra(i) ~= mia then s.colpitori[G.percorso(i)] = true end
        local n = s.nem
        if n and not n.meta and not n.sconfitta and G.percorso(b) == n.percorso then
            x.dopo(700, function()
                if n.meta or n.sconfitta or X.s ~= s then return end
                local v, max = G.vita(n.attore)
                if v and max and v > 0 and v < max * 0.5 then n.meta = true; parla(s, n.n, 'meta') end
            end)
        end
    end

    function X.uccisione(e)
        if e.bIsLoadGameReapply == true then log('Morte riapplicata dal caricamento: ignorata'); return end
        local s, b, i = X.s, e.Target, e.Instigator
        local p = G.percorso(b)
        if not s or not p or s.visti[p] then return end
        s.visti[p] = true; s.eventi = s.eventi + 1
        local mia = G.squadra_giocatore(X.m); local sq, sqi = G.squadra(b), G.squadra(i)
        local tipo, parola, dettagli = G.attacco(e.InstigatorAbility, D.attacchi)
        local cat, perche, tag = G.categoria(b, D.ranghi)
        local fianco
        if D.config.sonda_fiancheggiamento then
            fianco = G.fiancheggiato(b, i)
            if fianco and (tipo == 'fuoco' or tipo == 'sconosciuto') then tipo = 'fiancheggiamento' end
        end
        local nemico = mia ~= nil and sq ~= nil and sq ~= mia
        local function nome_di(a) local t = G.nome(a); return t ~= '' and t or nil end
        local autore_nome = mia and sqi == mia and nome_di(i) or nil
        log(nemico and 'NEMICO SCONFITTO' or 'CADUTO (non nemico o squadra ignota)', '|', G.classe(b), '| nome', G.nome(b), '| categoria', cat, perche or '-')
        log('   attacco', tipo, parola or '-', '| autore', G.classe(i), sqi == mia and mia and '(giocatore)' or '(altro)',
            '| danno', e.DamageReceived, '| critico', e.bWasCriticalDamage, '| fianco', fianco)
        log('   abilita', dettagli, '| tag', table.concat(tag, ','))
        if nemico and s.nem and s.nem.percorso == p then
            s.nem.sconfitta, s.nem.attacco, s.nem.operativo = true, tipo, autore_nome
            log('LA NEMESI E CADUTA:', s.nem.n.nome)
            if fase >= 5 and K.resa_possibile(s.nem.n) then chiedi_resa(s, 1) end
        elseif nemico then
            s.vittime[#s.vittime + 1] = { classe = G.classe(b), categoria = cat, nemico = true, attacco = tipo,
                autore = mia and sqi == mia and 'giocatore' or 'altro', operativo = autore_nome, mai_colpito = not s.colpitori[p] }
        else
            if s.nem and G.percorso(i) == s.nem.percorso then
                s.nem.ha_abbattuto = s.nem.ha_abbattuto + 1
                if sq == mia then s.nem.caduto = nome_di(b); annuncia(s, s.nem.n, 'abbatte') end
            end
            local nome = G.nome(b)
            for _, c in ipairs(s.stato and s.stato.reclute or {}) do if c.nome == nome then s.reclute_morte[#s.reclute_morte + 1] = nome end end
        end
    end

    -- Comandi di prova ------------------------------------------------------
    local function bersaglio()
        if X.s and X.s.stato then return X.s.stato end
        if fase >= 3 then
            local c = G.campagna(); local a = apri_campagna(c)
            if a then return a.stato, function() x.archivio.salva(c.id, a) end end
        end
        X.prova = X.prova or nuovo()
        return X.prova
    end
    local function crea(s, attacco)
        return K.genera(s, { classe = 'prova', categoria = 'ufficiale', attacco = attacco or 'esplosivo' })
    end
    function X.prova_crea(attacco)
        local s, salva = bersaglio()
        if s.nemesi then log('PROVA: esiste gia', s.nemesi.nome); return end
        local n = crea(s, attacco); n.ritorno = s.missioni + 1
        if X.s and X.s.stato == s then X.s.atteso, X.s.tentativi = true, 0 end
        if salva then salva() end
        log('PROVA: creata', n.nome, '| ' .. table.concat(n.contromisure, ','), fase < 3 and '(solo in memoria: fase 2)' or '')
    end
    function X.prova_grado(g)
        local s, salva = bersaglio(); local n = s.nemesi
        if not n then log('PROVA: prima crea una nemesi'); return end
        K.imposta_grado(s, n, math.max(1, math.min(3, g or K.grado(n) % 3 + 1)))
        if salva then salva() end
        log('PROVA:', n.nome, 'ora e', K.nome_grado(n), '|', table.concat(n.contromisure, ','))
    end
    local giro = 0
    function X.prova_dialogo(momento)
        local lista = { 'ritorno', 'meta', 'resa', 'indizio' }
        if not D.dialoghi.momenti[momento] then giro = giro % 4 + 1; momento = lista[giro] end
        -- Su una copia: il dialogo di prova non cambia la campagna.
        local s = H.copia((bersaglio())); local n = s.nemesi or crea(s)
        if momento == 'resa' then n.rispetto = 5 end
        if momento == 'ritorno' then x.finestra.apri(V.annuncio(s, n, 'motto'), function() end) end
        x.finestra.apri(V.apri(s, n, momento), function(i) log('PROVA dialogo', momento, 'scelta', i) end)
    end
    -- Cambia l'aspetto del primo nemico in campo. Solo grafica: statistiche e campagna non cambiano.
    function X.prova_aspetto()
        local a = G.nemici(X.m)[1]
        if not a then log('PROVA aspetto: serve una missione con nemici in campo'); return end
        local s = H.copia((bersaglio())); local n = s.nemesi or crea(s)
        x.aspetto.descrivi(a); x.aspetto.applica(n, a)
        log('PROVA aspetto: finita, guarda', G.classe(a))
    end
    function X.prova_ferito()
        if not X.s then log('PROVA ferito: serve una missione in corso'); return end
        x.feriti.prova(X.m)
    end
    function X.prova_stato()
        local s = bersaglio(); local n, c = s.nemesi, G.campagna()
        log('STATO | fase', fase, '| campagna', c.id, '| turno', c.turno, '| missioni', s.missioni, '| senza nemesi', s.senza_nemesi, '| reclute', #s.reclute)
        if n then log('  ', n.nome, K.nome_grado(n), '| ritorno dalla missione', n.ritorno, '| rispetto', n.rispetto, '| rancore', n.rancore, '|', table.concat(n.contromisure, ',')) end
        if X.s then inventario(X.m) end
    end
    return X
end
return P
