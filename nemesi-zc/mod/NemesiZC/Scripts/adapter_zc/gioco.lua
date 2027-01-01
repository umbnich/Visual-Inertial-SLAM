-- Letture dagli oggetti del gioco. Ogni nome viene dall'SDK di Dekita (settembre 2026).
local G = {}
function G.valido(o)
    if o == nil then return false end
    local ok, v = pcall(function() return o:IsValid() end)
    return ok and v == true
end
local function prova(f, ...) local ok, v = pcall(f, ...); if ok then return v end end
G.prova = prova
function G.percorso(o) return G.valido(o) and prova(function() return o:GetFullName() end) or nil end
function G.classe(o) return G.valido(o) and prova(function() return o:GetClass():GetFullName() end) or '' end
function G.testo(x)
    if type(x) == 'string' then return x end
    return prova(function() return x:ToString() end) or ''
end
function G.tag(t) local s = prova(function() return t.TagName:ToString() end) or ''; return s == 'None' and '' or s end
function G.tag_lista(c)
    local r = {}
    prova(function() c.GameplayTags:ForEach(function(_, e) local s = G.tag(e:get()); if s ~= '' then r[#r + 1] = s end end) end)
    return r
end
function G.guid(g)
    return prova(function()
        if g.A == 0 and g.B == 0 and g.C == 0 and g.D == 0 then return nil end
        return string.format('%08X-%08X-%08X-%08X', g.A & 0xFFFFFFFF, g.B & 0xFFFFFFFF, g.C & 0xFFFFFFFF, g.D & 0xFFFFFFFF)
    end)
end
function G.squadra(a)
    return G.valido(a) and prova(function() return a:GetCharacterClassComponent():GetTeam():GetFullName() end) or nil
end
function G.squadra_giocatore(m) return G.valido(m) and prova(function() return m.PlayerTeam:GetFullName() end) or nil end
function G.vita(a)
    local v, m = prova(function() return a:GetHealth() end), prova(function() return a:GetMaxHealth() end)
    return tonumber(v), tonumber(m)
end
local function nome_fr(a) return prova(function() return a:GetNameFragmentInstance() end) end
-- Non si usa GetFullName del frammento: UE4SS lo interpreta come percorso dell'oggetto.
function G.nome(a)
    local f = nome_fr(a); if not G.valido(f) then return '' end
    local n, c = G.testo(f.FirstName), G.testo(f.LastName)
    return (n .. ' ' .. c):gsub('^%s+', ''):gsub('%s+$', '')
end
function G.imposta_nome(a, nome)
    local f = nome_fr(a); if not G.valido(f) then return false end
    local n, c = nome:match('^(%S+)%s+(.+)$')
    return prova(function() f:SetFullName(FText(n or nome), FText(c or '')); return true end) == true
end
function G.nemici(m)
    local r, mia = {}, G.squadra_giocatore(m)
    if not mia then return r end
    for _, a in pairs(prova(FindAllOf, 'BitReactorGameCharacter') or {}) do
        local sq = G.squadra(a)
        if sq and sq ~= mia then local v = G.vita(a); if v and v > 0 then r[#r + 1] = a end end
    end
    return r
end
function G.alleati(m)
    local r, mia = {}, G.squadra_giocatore(m)
    for _, a in pairs(mia and prova(FindAllOf, 'BitReactorGameCharacter') or {}) do if G.squadra(a) == mia then r[#r + 1] = a end end
    return r
end
function G.asc(a) local x = prova(function() return a.AbilitySystemComponent end); return G.valido(x) and x or nil end
-- Gruppo di statistiche del personaggio, cercato per nome di classe.
function G.insieme(a, nome)
    local x, r = G.asc(a), nil
    if x then prova(function() x.SpawnedAttributes:ForEach(function(_, e)
        local s = e:get(); if G.classe(s):find(nome, 1, true) then r = s; return true end
    end) end) end
    return r
end
function G.percorso_classe(c) return (G.percorso(c) or ''):match('^%S+%s+(.+)$') end
function G.abilita(a)
    local r, visto, x = {}, {}, G.asc(a)
    if x then prova(function()
        x.ActivatableAbilities.Items:ForEach(function(_, e)
            local p = prova(function() return G.percorso_classe(e:get().Ability:GetClass()) end)
            if p and not visto[p] then visto[p] = true; r[#r + 1] = p end
        end)
    end) end
    return r
end
function G.campagna()
    local r, gi = { altre = 0 }, prova(FindFirstOf, 'BrunoGameInstance')
    if not G.valido(gi) then return r end
    prova(function()
        local d = gi.StrategyData
        r.turno = tonumber(d.StrategyTurn); r.missione = G.guid(d.CurrentMissionID)
        local id = {}
        d.ActiveCampaigns:ForEach(function(k) local g = G.guid(k:get()); if g then id[#id + 1] = g end end)
        table.sort(id); r.id, r.altre = id[1], math.max(0, #id - 1)
    end)
    return r
end
local function cerca(testo, regole, campo)
    testo = testo:lower()
    for _, r in ipairs(regole) do for _, p in ipairs(r.parole) do if testo:find(p, 1, true) then return r[campo], p end end end
end
function G.categoria(a, regole)
    local t = G.classe(a)
    local comp = prova(function() return a:GetCharacterClassComponent() end)
    local tag = G.tag_lista(prova(function() return comp:BP_GetOwnedGameplayTags() end))
    if G.valido(comp) then tag[#tag + 1] = G.tag(prova(function() return comp.CharacterClass.ClassTag end)) end
    local c, parola = cerca(t .. ' ' .. table.concat(tag, ' '), regole, 'categoria')
    if prova(function() return a.bDieByCinematicOnly end) == true and c ~= 'boss' then c, parola = 'trama', 'bDieByCinematicOnly' end
    return c or 'comune', parola, tag
end
function G.attacco(ab, regole)
    if not G.valido(ab) then return 'sconosciuto', nil, '' end
    local p = { G.classe(ab), G.tag(prova(function() return ab.AbilityID end)), G.tag(prova(function() return ab.AbilityType end)) }
    for _, campo in ipairs({ 'WeaponTypeTags', 'DeathTypeOverrideTags' }) do
        p[#p + 1] = table.concat(G.tag_lista(prova(function() return ab[campo] end)), ',')
    end
    local t = table.concat(p, ' | ')
    local tipo, parola = cerca(t, regole, 'tipo')
    return tipo or 'sconosciuto', parola, t
end
function G.fiancheggiato(bersaglio, autore)
    local cdo = StaticFindObject('/Script/BitReactorGame.Default__BitReactorGameStatics')
    if not (G.valido(cdo) and G.valido(autore)) then return nil end
    return prova(function()
        return cdo:IsCoverFlankedByShooter(bersaglio, autore, 1) == true or cdo:IsCoverFlankedByShooter(bersaglio, autore, 2) == true
    end)
end
return G
