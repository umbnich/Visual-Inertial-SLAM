-- Registro dedicato (nemesi.log) piu' copia in UE4SS.log.
local R = { cartella = nil, file = nil }
function R.apri(cartella)
    R.cartella = cartella
    local p = cartella .. '/nemesi.log'
    pcall(function()
        os.remove(cartella .. '/nemesi.precedente.log'); os.rename(p, cartella .. '/nemesi.precedente.log')
        R.file = io.open(p, 'w')
    end)
end
function R.scrivi(...)
    local t = {}
    for i = 1, select('#', ...) do t[i] = tostring((select(i, ...))) end
    local riga = table.concat(t, ' ')
    pcall(print, '[NemesiZC] ' .. riga .. '\n')
    if R.file then pcall(function() R.file:write(os.date('%H:%M:%S '), riga, '\n'); R.file:flush() end) end
end
return R
