-- Sceglie testi e scelte; non sa nulla di finestre.
local caso = require('core.caso')
local T = {}
function T.crea(D, K)
    local V = {}
    local function riempi(t, n)
        local a = D.dialoghi.attacchi[n.attacco] or D.dialoghi.attacchi.sconosciuto
        local valori = { nome = n.nome, come = a.come, ricordo = a.ricordo, cicatrice = n.cicatrice, grado = K.nome_grado(n) }
        return (t:gsub('{(%w+)}', function(k) return valori[k] or '{' .. k .. '}' end))
    end
    -- momento: ritorno, meta, resa, indizio. Evita di ripetere l'ultima variante usata.
    function V.apri(s, n, momento)
        local m = assert(D.dialoghi.momenti[momento], 'momento sconosciuto: ' .. tostring(momento))
        n.ultime = n.ultime or {}
        local i = caso.intero(s, 1, #m.testi)
        if i == n.ultime[momento] then i = i % #m.testi + 1 end
        n.ultime[momento] = i
        local scelte = {}
        if momento == 'resa' then
            for _, id in ipairs(K.scelte_resa(n)) do
                scelte[#scelte + 1] = { id = id, testo = riempi(m.scelte[id].testo, n), risposta = riempi(m.scelte[id].risposta, n) }
            end
        else
            for _, c in ipairs(m.scelte) do
                scelte[#scelte + 1] = { id = c.id, testo = riempi(c.testo, n), risposta = riempi(c.risposta, n),
                    rispetto = c.rispetto, rancore = c.rancore }
            end
        end
        return { momento = momento, titolo = riempi(m.titolo, n), testo = riempi(m.testi[i], n), scelte = scelte }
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
