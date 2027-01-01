-- Aspetto della nemesi: statura, colori e segni, solo con cio' che il personaggio possiede gia'.
local G = require('adapter_zc.gioco')
local A = {}
local function contiene(t, parole)
    t = t:lower()
    for _, p in ipairs(parole) do if t:find(p, 1, true) then return true end end
    return false
end
local function scorri(lista, f) return G.prova(function() lista:ForEach(function(_, e) local v = e:get(); if G.valido(v) then f(v) end end) end) end

function A.crea(D, log)
    local C, X = D.aspetto, {}
    local function maglie(a)
        local r, c = {}, G.prova(StaticFindObject, '/Script/Engine.SkeletalMeshComponent')
        if G.valido(c) then scorri(G.prova(function() return a:K2_GetComponentsByClass(c) end), function(m) r[#r + 1] = m end) end
        return r
    end
    -- Pezzi, colori e valori del sistema di personalizzazione del gioco, su questo solo personaggio.
    local function frammenti(a)
        local r, inst = {}, G.prova(function() return a:GetCustomizationInstance() end)
        if not G.valido(inst) then return r, nil end
        local function entra(lista, posto, livello)
            scorri(lista, function(f)
                local cl = G.classe(f)
                if cl:find('FragmentInstanceSlot', 1, true) then
                    local nome = G.tag(G.prova(function() return f.SlotNameTag end))
                    r[#r + 1] = { tipo = 'pezzo', posto = nome, f = f }
                    if livello < 6 then entra(G.prova(function() return f:GetFragmentInstances() end), nome, livello + 1) end
                else
                    local tipo = cl:find('MaterialColor', 1, true) and 'colore' or cl:find('MaterialScalar', 1, true) and 'valore'
                    if tipo then
                        r[#r + 1] = { tipo = tipo, posto = posto, f = f,
                            parametro = G.testo(G.prova(function() return f.MaterialTarget.MaterialParameterName end)) }
                    end
                end
            end)
        end
        entra(G.prova(function() return inst:GetFragmentInstances() end), '', 1)
        return r, inst
    end
    -- Nomi dei parametri numerici di un materiale, risalendo ai materiali da cui deriva.
    local function parametri(mat)
        local r, visti = {}, {}
        for _ = 1, 6 do
            if not G.valido(mat) then break end
            G.prova(function() mat.ScalarParameterValues:ForEach(function(_, e)
                local nome = e:get().ParameterInfo.Name:ToString()
                if not visti[nome] then visti[nome] = true; r[#r + 1] = nome end
            end) end)
            mat = G.prova(function() return mat.Parent end)
        end
        return r
    end
    local function materiali(a, f)
        for _, m in ipairs(maglie(a)) do
            for i = 0, math.min(16, tonumber(G.prova(function() return m:GetNumMaterials() end)) or 0) - 1 do
                local mat = G.prova(function() return m:GetMaterial(i) end)
                if G.valido(mat) then f(m, i, mat) end
            end
        end
    end

    function X.descrivi(a)
        log('ASPETTO di', G.classe(a))
        for _, x in ipairs((frammenti(a))) do
            local pezzo = x.tipo == 'pezzo' and G.percorso(G.prova(function() return x.f:GetCustomizationPartDefinition() end))
            log('   ', x.tipo, x.posto, x.parametro or '', pezzo or '')
        end
        materiali(a, function(_, i, mat) log('    materiale', i, G.percorso(mat), '|', table.concat(parametri(mat), ',')) end)
    end

    function X.applica(n, a, grado)
        local colore, colorati, segnati = C.colori[n.colore], 0, 0
        -- 1. Statura. Si tocca solo un modello ancora a misura normale, cosi' non si somma.
        local alta = false
        if (C.statura[grado] or 1) ~= 1 then
            alta = G.prova(function()
                local s, k = a.Mesh.RelativeScale3D, C.statura[grado]
                if math.abs(s.X - 1) > 0.001 then return false end
                a.Mesh:SetRelativeScale3D({ X = k, Y = k, Z = k }); return true
            end) == true
        end
        -- 2. Colori.
        local lista, inst = frammenti(a)
        for _, x in ipairs(colore and lista or {}) do
            if x.tipo == 'colore' and not contiene(x.posto .. ' ' .. x.parametro, C.escludi)
                and G.prova(function() x.f:SetColor(colore); return true end) then colorati = colorati + 1 end
        end
        if colorati > 0 then G.prova(function() inst:RefreshCustomization() end) end
        -- 3. Segni dello scontro, dopo i colori perche' l'aggiornamento puo' rifare i materiali.
        local base = math.min(1, C.forza_segni * math.max(1, n.sconfitte + 1))
        materiali(a, function(m, i, mat)
            local din
            for _, p in ipairs(parametri(mat)) do
                if contiene(p, C.segni) then
                    din = din or G.prova(function() return m:CreateDynamicMaterialInstance(i, mat, FName('None')) end)
                    local v = contiene(p, C.segni_per_attacco[n.attacco] or {}) and math.min(1, base * 1.5) or base
                    if G.valido(din) and G.prova(function()
                        local ora = tonumber(din:K2_GetScalarParameterValue(FName(p))) or 0
                        din:SetScalarParameterValue(FName(p), math.max(ora, v)); return true
                    end) then segnati = segnati + 1 end
                end
            end
        end)
        log('Aspetto di', n.nome, '| colore', n.colore, 'su', colorati, 'parti | segni', segnati, '| statura cambiata', alta)
        return colorati, segnati
    end
    return X
end
return A
