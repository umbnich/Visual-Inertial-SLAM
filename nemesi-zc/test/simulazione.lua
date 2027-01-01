-- Uso, dalla cartella nemesi-zc:  lua test/simulazione.lua [seme] [missioni]
package.path = 'mod/NemesiZC/Scripts/?.lua;' .. package.path
local D = {}
for _, n in ipairs({ 'regole', 'nomi', 'dialoghi', 'contromisure' }) do D[n] = require('data.' .. n) end
local K = require('core.nemesi').crea(D); local V = require('core.dialoghi').crea(D, K); local caso = require('core.caso')
local seme, quante = tonumber(arg[1]) or os.time() % 100000, tonumber(arg[2]) or 20
local s, g = K.nuovo(seme), { seme = caso.seme_valido(seme * 31 + 7) }
local ATT = { 'esplosivo', 'cecchino', 'corpo_a_corpo', 'fiancheggiamento', 'forza', 'fuoco' }
local function parla(n, m)
    local d = V.apri(s, n, m); print('   [' .. d.titolo .. '] ' .. d.testo)
    local i = caso.numero(g) < 0.7 and (m == 'resa' and #d.scelte or 1) or caso.intero(g, 1, #d.scelte)
    local c = V.scegli(n, d, i); print('     > ' .. c.testo); print('     ' .. c.risposta); return c.id
end
local DICE = {
    nata = function(e) return ('NASCE %s (%s): %s'):format(e.nemesi.nome, K.nome_grado(e.nemesi), e.nemesi.cicatrice) end,
    promossa = function(e) return ('%s sale a %s. Debolezza: %s'):format(e.nemesi.nome, K.nome_grado(e.nemesi), D.contromisure[e.debolezza].debolezza) end,
    sfuggita = function(e) return e.nemesi.nome .. ' sfugge.' end,
    uccisa = function(e) return e.nemesi.nome .. ' muore. Arma: ' .. e.arma.nome end,
    liberata = function(e) return e.nemesi.nome .. ' se ne va per sempre.' end,
    interrogata = function(e) return e.nemesi.nome .. ' parla. La prossima nemesi avrà una debolezza nota.' end,
    reclutata = function(e) return e.nemesi.nome .. ' accetta. Arriverà più avanti.' end,
    recluta_in_arrivo = function(e) return e.nemesi.nome .. ' si unisce alla squadra.' end,
    indizio = function(e) return 'Indizio ' .. e.numero .. ' su ' .. e.nemesi.nome end,
    recluta_morta = function(e) return e.nemesi.nome .. ' cade in missione.' end,
}
print('Seme ' .. seme)
for m = 1, quante do
    print(('\n== Missione %d'):format(m))
    local r, rap = K.inizio_missione(s), { vittime = {} }
    if r.traditore then print('   TRADIMENTO: ' .. r.traditore.nome); K.tradisci(s, r.traditore.nome); r.ritorna = true end
    if r.ritorna then
        local n, sc = s.nemesi, { attacco = caso.uno_di(g, ATT), operativo = caso.uno_di(g, { 'Alfa', 'Beta', 'Gamma' }), sconfitta = caso.numero(g) < 0.85 }
        print('   Contromisure: ' .. table.concat(n.contromisure, ', '))
        print('   ' .. V.annuncio(s, n, 'motto').testo); parla(n, 'ritorno'); parla(n, 'meta')
        if sc.sconfitta and K.resa_possibile(n) then sc.scelta = parla(n, 'resa') end
        rap.scontro = sc
    end
    for i = 1, caso.intero(g, 1, 3) do
        rap.vittime[i] = { categoria = caso.uno_di(g, { 'comune', 'ufficiale', 'elite', 'boss' }), nemico = true, autore = 'giocatore',
            attacco = caso.uno_di(g, ATT), operativo = 'Alfa', mai_colpito = caso.numero(g) < 0.3 }
    end
    rap.vittime[#rap.vittime].ultimo = true
    for _, e in ipairs(K.fine_missione(s, rap)) do
        print('   * ' .. DICE[e.tipo](e))
        if e.tipo == 'recluta_in_arrivo' then K.recluta_arrivata(e.nemesi) elseif e.tipo == 'indizio' then parla(e.nemesi, 'indizio') end
    end
    if s.nemesi then print(('   (%s: rispetto %d, rancore %d)'):format(s.nemesi.nome, s.nemesi.rispetto, s.nemesi.rancore)) end
end
