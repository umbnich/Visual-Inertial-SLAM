-- Regole del ferito che cammina. Lua puro.
local F = {}
-- stato: nil (sta bene), 'a_terra', 'ferito'. Restituisce il nuovo stato e true se si e' appena rialzato.
function F.passa(stato, a_terra, morto)
    if morto then return nil, false end
    if a_terra then return 'a_terra', false end
    if stato == 'a_terra' then return 'ferito', true end
    return stato, false
end
-- altri: { { x, y, z, sano } }
function F.accompagnato(io, altri, distanza)
    for _, a in ipairs(altri) do
        if a.sano and (a.x - io.x) ^ 2 + (a.y - io.y) ^ 2 + (a.z - io.z) ^ 2 <= distanza ^ 2 then return true end
    end
    return false
end
-- v: passo (distanza per punto), azioni, movimento (punti solo movimento).
-- Se il gioco non gli da' punti solo movimento, gli resta un'azione: altrimenti non potrebbe muoversi.
function F.limiti(v, aiutato, D)
    local blocca = v.movimento > 0
    return { passo = v.passo * (aiutato and D.passo_accompagnato or D.passo_solo),
        azioni = blocca and 0 or math.min(1, v.azioni), blocca = blocca }
end
return F
