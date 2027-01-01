-- Sceglie testi e scelte; non sa nulla di finestre.
local caso = require('core.caso')
local T = {}
function T.crea(D, K)
    local V, F = {}, D.dialoghi
    local function valori(n)
        local a, m = F.attacchi[n.attacco] or F.attacchi.sconosciuto, n.memoria or {}
        return { nome = n.nome, come = a.come, ricordo = a.ricordo, cicatrice = n.cicatrice, grado = K.nome_grado(n), motto = n.motto,
            operativo = m.operativo, caduto = m.caduto, ultime = F.voci[n.tratto].ultime }
    end
    local function riempi(t, n)
        local v = valori(n)
        return (t:gsub('{(%w+)}', function(k) return v[k] or '{' .. k .. '}' end))
    end
    -- Un testo o una lista di varianti.
    local function uno(s, x) return type(x) == 'table' and caso.uno_di(s, x) or x end
    local function aggiungi(l, altri) for _, t in ipairs(altri or {}) do l[#l + 1] = t end end

    -- Evita di ripetere l'ultima frase usata.
    local function pesca(s, n, momento)
        local ricordi, frasi = {}, {}
        if momento == 'ritorno' then
            for k in pairs(n.memoria or {}) do ricordi[#ricordi + 1] = k end
            table.sort(ricordi)   -- ordine stabile: stesso seme, stessa frase
            local nomi = ricordi; ricordi = {}
            for _, k in ipairs(nomi) do aggiungi(ricordi, F.memoria[k]) end
        end
        if #ricordi > 0 and caso.numero(s) < F.probabilita_memoria then frasi = ricordi
        else
            aggiungi(frasi, F.momenti[momento].testi)
            aggiungi(frasi, F.voci[n.tratto][momento])
            aggiungi(frasi, (F.attacchi[n.attacco] or F.attacchi.sconosciuto)[momento])
        end
        n.ultime = n.ultime or {}
        local i = caso.intero(s, 1, #frasi)
        if frasi[i] == n.ultime[momento] then i = i % #frasi + 1 end
        n.ultime[momento] = frasi[i]
        return frasi[i]
    end

    -- momento: ritorno, meta, resa, indizio.
    function V.apri(s, n, momento)
        local m = assert(F.momenti[momento], 'momento sconosciuto: ' .. tostring(momento))
        local testo, scelte = pesca(s, n, momento), {}
        local function scelta(id, c)
            scelte[#scelte + 1] = { id = id, testo = riempi(uno(s, c.testo), n), risposta = riempi(uno(s, c.risposta), n),
                rispetto = c.rispetto, rancore = c.rancore }
        end
        if momento == 'resa' then for _, id in ipairs(K.scelte_resa(n)) do scelta(id, m.scelte[id]) end
        else for _, c in ipairs(m.scelte) do scelta(c.id, c) end end
        return { momento = momento, titolo = riempi(m.titolo, n), testo = riempi(testo, n), scelte = scelte }
    end
    -- Frasi a schermo senza scelte: 'motto' a inizio scontro, 'abbatte' quando cade un operativo.
    function V.annuncio(s, n, tipo)
        local t = tipo == 'motto' and n.motto or uno(s, F.voci[n.tratto][tipo])
        return { momento = tipo, titolo = riempi('{nome} · {grado}', n), testo = '«' .. riempi(t, n) .. '»', scelte = {},
            durata = tipo == 'motto' and 4500 or 3000 }
    end
    function V.scegli(n, dialogo, i)
        local c = dialogo.scelte[i]
        if not c then return nil end
        if c.rispetto or c.rancore then K.cambia(n, c.rispetto, c.rancore) end
        return c
    end
    return V
end
return T
