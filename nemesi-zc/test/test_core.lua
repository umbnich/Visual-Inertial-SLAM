package.path = 'mod/NemesiZC/Scripts/?.lua;' .. package.path
local D = {}
for _, n in ipairs({ 'regole', 'nomi', 'dialoghi', 'contromisure', 'config', 'aspetto' }) do D[n] = require('data.' .. n) end
local K = require('core.nemesi').crea(D)
local V = require('core.dialoghi').crea(D, K)
local J, H = require('core.json'), require('core.cronologia')
local ok, ko = 0, 0
local function prova(nome, f)
    local r, e = xpcall(f, debug.traceback)
    if r then ok = ok + 1 else ko = ko + 1; print('FALLITO ' .. nome .. '\n' .. e) end
end
local function uguale(a, b, m) if a ~= b then error((m or '') .. ' atteso ' .. tostring(b) .. ', trovato ' .. tostring(a), 2) end end
local function vittima(t)
    local v = { classe = 'X', categoria = 'ufficiale', autore = 'giocatore', nemico = true, attacco = 'esplosivo' }
    for k, x in pairs(t or {}) do v[k] = x end
    return v
end
local function con_nemesi(seme, att) local s = K.nuovo(seme or 7); return s, K.genera(s, vittima({ attacco = att or 'esplosivo' })) end
local function vinci(s, att, scelta) return K.fine_missione(s, { scontro = { sconfitta = true, attacco = att or 'fuoco', scelta = scelta } }) end

prova('nascita: solo ufficiali ed elite nemici uccisi dal giocatore', function()
    for _, t in ipairs({ { categoria = 'boss' }, { categoria = 'trama' }, { categoria = 'comune' }, { autore = 'altro' }, { nemico = false } }) do
        for seme = 1, 300 do
            local s = K.nuovo(seme); s.senza_nemesi = 99
            K.fine_missione(s, { vittime = { vittima(t) } })
            assert(not s.nemesi, 'nata da ' .. (t.categoria or t.autore or 'operativo'))
        end
    end
end)
prova('probabilita: 15, 30, 45 per cento e garanzia', function()
    local s = K.nuovo(1)
    uguale(K.probabilita(s, vittima()), 0.15)
    uguale(K.probabilita(s, vittima({ ultimo = true })), 0.30)
    assert(math.abs(K.probabilita(s, vittima({ ultimo = true, mai_colpito = true })) - 0.45) < 1e-9)
    s.senza_nemesi = 7; assert(K.probabilita(s, vittima()) < 1)
    s.senza_nemesi = 8; uguale(K.probabilita(s, vittima()), 1)
end)
prova('probabilita: frequenza reale vicina al 15 per cento', function()
    local nate = 0
    for i = 1, 20000 do
        local s = K.nuovo(i * 7919); K.fine_missione(s, { vittime = { vittima() } })
        if s.nemesi then nate = nate + 1 end
    end
    assert(nate > 2800 and nate < 3200, 'nate ' .. nate)
end)
prova('garanzia: la nona missione la fa nascere', function()
    local s = K.nuovo(3)
    for _ = 1, 8 do K.fine_missione(s, { vittime = {} }) end
    K.fine_missione(s, { vittime = { vittima() } }); assert(s.nemesi)
end)
prova('una sola nemesi attiva', function()
    local s, n = con_nemesi(); s.senza_nemesi = 99
    for _ = 1, 50 do K.fine_missione(s, { vittime = { vittima(), vittima() } }) end
    uguale(s.nemesi, n); uguale(s.prossimo_id, 2)
end)
prova('ritorno dopo 2-3 missioni', function()
    local visti = {}
    for seme = 1, 200 do
        local s = K.nuovo(seme); s.senza_nemesi = 8
        K.fine_missione(s, { vittime = { vittima() } })
        local attesa = 0
        repeat attesa = attesa + 1; local r = K.inizio_missione(s).ritorna; if not r then K.fine_missione(s, {}) end until r
        visti[attesa] = true; assert(attesa == 2 or attesa == 3, 'attesa ' .. attesa)
    end
    assert(visti[2] and visti[3])
end)
prova('contromisura legata all\'attacco', function()
    for a, c in pairs(D.regole.contromisura_per_attacco) do local _, n = con_nemesi(5, a); uguale(n.contromisure[1], c); uguale(n.attacco, a) end
    local _, n = con_nemesi(5, 'mai_visto'); uguale(#n.contromisure, 1); uguale(n.attacco, 'sconosciuto')
end)
prova('gradi, contromisure senza doppioni e debolezze', function()
    for seme = 1, 200 do
        local s, n = con_nemesi(seme)
        for g = 1, 3 do
            uguale(K.nome_grado(n), D.regole.gradi[g]); uguale(#n.contromisure, g); uguale(#n.debolezze, g - 1)
            local v = {}; for _, c in ipairs(n.contromisure) do assert(not v[c]); v[c] = true end
            vinci(s, 'esplosivo')
        end
        uguale(s.nemesi, nil); uguale(s.storia[1].esito, 'uccisa'); uguale(#s.premi, 1)
    end
end)
prova('se sfugge non sale di grado e torna', function()
    local s, n = con_nemesi()
    K.fine_missione(s, { scontro = { sconfitta = false } })
    uguale(n.sconfitte, 0); assert(n.ritorno >= s.missioni + 2)
end)
prova('debolezza nota dimezza la contromisura', function()
    local s, n = con_nemesi(); uguale(K.intensita(n, 'corazza'), 1); uguale(K.intensita(n, 'congegno'), 0)
    vinci(s); uguale(K.intensita(n, 'corazza'), 0.5)
end)
prova('valori tra 0 e 5', function()
    local _, n = con_nemesi(); K.cambia(n, -50, 50); uguale(n.rispetto, 0); uguale(n.rancore, 5); K.cambia(n, 0, -50); uguale(n.rancore, 0)
end)
prova('rispetto: al massimo 1 per incontro', function()
    local s, n = con_nemesi(); n.rispetto = 0
    for _ = 1, 10 do K.cambia(n, 1) end; uguale(n.rispetto, 1)
    vinci(s); K.cambia(n, 5); uguale(n.rispetto, 2)
end)
prova('reclutamento impossibile prima del terzo scontro', function()
    for seme = 1, 100 do
        local s, n = con_nemesi(seme)
        for scontro = 1, 3 do
            uguale(K.resa_possibile(n), scontro == 3)
            K.cambia(n, 5)
            if scontro < 3 then vinci(s, 'corpo_a_corpo', 'recluta'); uguale(#s.reclute, 0) end
        end
        uguale(n.rispetto, 3); uguale(#K.scelte_resa(n), 4)
        vinci(s, 'fuoco', 'recluta'); uguale(#s.reclute, 1); uguale(#s.premi, 0)
        local c = s.reclute[1]; uguale(#c.contromisure, 3); uguale(c.arrivata, false)
        assert(c.arrivo > s.missioni, 'arrivo immediato')
    end
end)
prova('recluta senza rispetto: scelta rifiutata', function()
    local s, n = con_nemesi(); n.sconfitte, n.rispetto = 2, 2; uguale(#K.scelte_resa(n), 3)
    vinci(s, 'fuoco', 'recluta'); uguale(#s.reclute, 0)
end)
prova('lascia e interroga sono definitivi', function()
    local s, n = con_nemesi(); n.sconfitte = 2; vinci(s, 'fuoco', 'lascia'); uguale(s.nemesi, nil); uguale(#s.premi, 0)
    s, n = con_nemesi(); n.sconfitte = 2; vinci(s, 'fuoco', 'interroga'); assert(s.informazioni)
    local m = K.genera(s, vittima()); uguale(#m.debolezze, 1); assert(not s.informazioni)
end)
local function recluta(seme, rancore)
    local s, n = con_nemesi(seme); K.imposta_grado(s, n, 3); n.rispetto = 3; vinci(s, 'fuoco', 'recluta')
    local c = s.reclute[1]; K.recluta_arrivata(c); c.rancore = rancore; return s, c
end
prova('tradimento: mai prima di 2 indizi', function()
    local tradimenti = 0
    for seme = 1, 300 do
        local s, c = recluta(seme, 3); local indizi = 0
        for _ = 1, 30 do
            local r = K.inizio_missione(s)
            if r.traditore then assert(indizi >= 2); assert(K.tradisci(s, c.nome)); tradimenti = tradimenti + 1; break end
            for _, e in ipairs(K.fine_missione(s, {})) do if e.tipo == 'indizio' then indizi = indizi + 1 end end
        end
        if s.nemesi then
            uguale(#s.reclute, 0); uguale(#s.nemesi.contromisure, 3); s.nemesi.rispetto = 5; uguale(#K.scelte_resa(s.nemesi), 3)
            vinci(s, 'fuoco'); uguale(s.nemesi, nil)
        end
    end
    assert(tradimenti > 250, 'tradimenti ' .. tradimenti)
end)
prova('tradimento: mai con rancore sotto 3', function()
    for seme = 1, 200 do local s = recluta(seme, 2); for _ = 1, 30 do K.fine_missione(s, {}); assert(not K.inizio_missione(s).traditore) end end
end)
prova('tradimento: rientra se il rancore cala', function()
    local s, c = recluta(1, 3); c.indizi, c.tradimento_pronto = 2, true; c.rancore = 2
    assert(not K.tradisci(s, c.nome)); K.fine_missione(s, {}); uguale(c.tradimento_pronto, false)
end)
prova('recluta morta: sparisce', function()
    local s, c = recluta(1, 3); K.fine_missione(s, { reclute_morte = { c.nome } }); uguale(#s.reclute, 0)
end)
prova('dialoghi: varianti, scelte, segnaposto', function()
    for m, x in pairs(D.dialoghi.momenti) do
        assert(#x.testi >= 5, m)
        local citano = 0
        for _, t in ipairs(x.testi) do if t:find('{come}') or t:find('{ricordo}') or t:find('{cicatrice}') then citano = citano + 1 end end
        if m ~= 'indizio' then assert(citano >= 4, m .. ' cita poco') end
        for a in pairs(D.dialoghi.attacchi) do
            local s, n = con_nemesi(11, a); uguale(n.attacco, a); local prima
            for _ = 1, 60 do
                local d = V.apri(s, n, m)
                assert(not (d.titolo .. d.testo):find('[{}]'), d.testo); assert(d.testo ~= prima, 'ripetuto'); prima = d.testo
                assert(#d.scelte >= 2 and #d.scelte <= 4)
                for _, c in ipairs(d.scelte) do assert(c.testo and c.risposta and not c.testo:find('{')) end
            end
        end
    end
end)
prova('dialoghi: voci, motto e aspetto completi', function()
    for _, t in ipairs(D.nomi.tratti) do
        local v = D.dialoghi.voci[t.id]; assert(#v.motti >= 2 and #v.abbatte >= 2 and v.ultime, t.id)
        for _, m in ipairs({ 'ritorno', 'meta', 'resa' }) do assert(#v[m] >= 2, t.id) end
    end
    for _, c in ipairs(D.nomi.colori) do local x = D.aspetto.colori[c]; assert(x.B <= x.R and x.B <= x.G or c == 'sangue', c) end
    for a in pairs(D.dialoghi.attacchi) do assert(D.aspetto.segni_per_attacco[a], a) end
end)
prova('memoria: ricorda chi, cosa e il motto', function()
    local s = K.nuovo(3); local v = vittima(); v.operativo = 'Hawks'; local n = K.genera(s, v); local motto = n.motto
    local function dice(t) for _ = 1, 200 do if V.apri(s, n, 'ritorno').testo:find(t, 1, true) then return true end end return false end
    assert(dice('Hawks')); uguale(V.annuncio(s, n, 'motto').testo, '«' .. motto .. '»')
    K.fine_missione(s, { scontro = { sconfitta = false, ha_abbattuto = 1, caduto = 'Trick' } })
    assert(not dice('Hawks')); assert(dice('Trick')); assert(dice('Stesso conto')); uguale(n.motto, motto)
    K.fine_missione(s, { scontro = { sconfitta = true, attacco = 'fuoco', operativo = 'Luco' } })
    assert(dice('Luco')); assert(not dice('Trick')); assert(not dice('Stesso conto')); uguale(J.scrivi(J.leggi(J.scrivi(s))), J.scrivi(s))
end)
prova('ferito: stati, aiuto e limiti', function()
    local F, C = require('core.feriti'), require('data.feriti')
    local function p(a, b, c) local s, r = F.passa(a, b, c); return tostring(s) .. tostring(r) end
    uguale(p(nil, false, false), 'nilfalse'); uguale(p(nil, true, false), 'a_terrafalse'); uguale(p('a_terra', false, false), 'feritotrue')
    uguale(p('ferito', false, false), 'feritofalse'); uguale(p('ferito', true, false), 'a_terrafalse'); uguale(p('a_terra', false, true), 'nilfalse')
    local io = { x = 0, y = 0, z = 0 }
    assert(F.accompagnato(io, { { x = 200, y = 0, z = 0, sano = true } }, 300)); assert(not F.accompagnato(io, { { x = 200, y = 0, z = 0, sano = false }, { x = 400, y = 0, z = 0, sano = true } }, 300))
    local l = F.limiti({ passo = 800, azioni = 2, movimento = 1 }, false, C); uguale(l.passo, 400); uguale(l.azioni, 0); uguale(l.blocca, true)
    l = F.limiti({ passo = 800, azioni = 2, movimento = 0 }, true, C); uguale(l.passo, 600); uguale(l.azioni, 1); uguale(l.blocca, false)
end)
prova('dialoghi: la scelta cambia i valori', function()
    local s, n = con_nemesi(); n.rispetto = 0; V.scegli(n, V.apri(s, n, 'ritorno'), 1); uguale(n.rispetto, 1)
    uguale(V.scegli(n, V.apri(s, n, 'ritorno'), 9), nil)
end)
prova('json: andata e ritorno', function()
    local s = con_nemesi(); s.strano = 'a"\\\n\1è{}'; local t = J.scrivi(s); uguale(J.scrivi(J.leggi(t)), t); uguale(J.leggi(t).strano, s.strano)
    for _, x in ipairs({ '', '{', '{"a":}', '[1,]', '{"a":1}x', 'os.exit()' }) do assert(not pcall(J.leggi, x), x) end
end)
prova('ricaricare un salvataggio riavvolge', function()
    local a = H.nuova(K.nuovo(9)); K.genera(a.stato, vittima())
    local function missione(t, m) local c = H.allinea(a, t, m); local l = H.copia(a.stato); vinci(l); H.concludi(a, t, m, l); return c end
    missione(1, 'A'); uguale(a.stato.nemesi.sconfitte, 1)
    assert(missione(1, 'A')); uguale(a.stato.nemesi.sconfitte, 1, 'stessa missione rifatta')
    missione(1, 'B'); uguale(a.stato.nemesi.sconfitte, 2, 'altra missione, stesso turno')
    assert(missione(1, 'A')); uguale(a.stato.nemesi.sconfitte, 1)
    missione(3, 'C'); assert(H.allinea(a, 2, 'Z')); uguale(a.stato.nemesi.sconfitte, 1)
    for t = 4, 60 do H.concludi(a, t, 'x', H.copia(a.stato)) end; uguale(#a.foto, H.MASSIMO)
end)
prova('ogni sconfitta rivela una debolezza, anche dopo un interrogatorio', function()
    local s = K.nuovo(4); s.informazioni = true; local n = K.genera(s, vittima()); uguale(#n.debolezze, 1)
    local e = vinci(s)[1]; uguale(e.tipo, 'promossa'); assert(e.debolezza); uguale(#n.debolezze, 2)
end)
prova('imposta_grado', function()
    local s, n = con_nemesi(); for _, g in ipairs({ 3, 1, 2 }) do K.imposta_grado(s, n, g); uguale(K.grado(n), g); uguale(#n.contromisure, g) end
end)
print(('core: %d prove riuscite, %d fallite'):format(ok, ko)); os.exit(ko == 0 and 0 or 1)
