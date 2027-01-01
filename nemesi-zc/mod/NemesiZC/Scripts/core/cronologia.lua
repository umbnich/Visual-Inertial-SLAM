-- Fotografie dello stato prima di ogni missione conclusa.
-- Se ricarichi un salvataggio precedente, la nemesi torna com'era allora.
local H = { MASSIMO = 20 }
function H.copia(v)
    if type(v) ~= 'table' then return v end
    local r = {}
    for k, x in pairs(v) do r[k] = H.copia(x) end
    return r
end
function H.nuova(stato) return { stato = stato, foto = {} } end
-- Restituisce true se ha riavvolto.
function H.allinea(a, turno, missione)
    if not turno then return false end
    for i, f in ipairs(a.foto) do
        if f.turno > turno or (f.turno == turno and f.missione == missione) then
            a.stato = H.copia(f.stato)
            for j = #a.foto, i, -1 do a.foto[j] = nil end
            return true
        end
    end
    return false
end
function H.concludi(a, turno, missione, nuovo)
    if turno then
        a.foto[#a.foto + 1] = { turno = turno, missione = missione or '', stato = a.stato }
        while #a.foto > H.MASSIMO do table.remove(a.foto, 1) end
    end
    a.stato = nuovo
end
return H
