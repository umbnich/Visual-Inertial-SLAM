-- Un file per campagna in NemesiZC/salvataggi. Non tocca i salvataggi del gioco.
local J, H = require('core.json'), require('core.cronologia')
local A = {}
local function leggi(p)
    local f = io.open(p, 'rb'); if not f then return nil end
    local t = f:read('a'); f:close()
    local ok, v = pcall(J.leggi, t)
    if ok and type(v) == 'table' and type(v.stato) == 'table' and v.stato.versione == 1 and type(v.foto) == 'table' then return v end
    return nil, true
end
function A.crea(cartella, log)
    local function percorso(id) return cartella .. '/salvataggi/' .. id:gsub('[^%w%-]', '_') .. '.json' end
    local X = {}
    function X.carica(id, nuovo)
        local p = percorso(id)
        local v, rotto = leggi(p)
        if v then return v end
        if rotto then
            log('ATTENZIONE: file della campagna illeggibile, lo conservo come .rotto')
            os.remove(p .. '.rotto'); os.rename(p, p .. '.rotto')
        end
        v = leggi(p .. '.bak')
        if v then log('Recuperata la copia precedente della campagna'); return v end
        return H.nuova(nuovo())
    end
    function X.salva(id, a)
        local p, testo = percorso(id), J.scrivi(a)
        local f, e = io.open(p .. '.tmp', 'wb')
        if not f then log('ERRORE: salvataggio non riuscito:', e); return false end
        local scritto = f:write(testo); local chiuso = f:close()
        if not (scritto and chiuso) then log('ERRORE: salvataggio incompleto'); return false end
        -- Un file rotto non deve sostituire la copia buona.
        if leggi(p) then os.remove(p .. '.bak'); os.rename(p, p .. '.bak') else os.remove(p) end
        local ok, m = os.rename(p .. '.tmp', p)
        if not ok then log('ERRORE: salvataggio non riuscito:', m) end
        return ok == true
    end
    return X
end
return A
