-- Avvia main.lua dentro un gioco finto. Verifica il comportamento della mod, non quello del gioco vero.
-- Uso: lua test/test_adapter.lua <scenario>; senza argomenti li esegue tutti.
local SCENARI = { 'fase2', 'agganci_assenti', 'finestra_rotta', 'reclutamento', 'ricarica', 'errori', 'gradi_fase3', 'resa_senza_risposta', 'aspetto', 'feriti' }
if not arg[1] then
    local ko = 0
    for _, s in ipairs(SCENARI) do
        local ok = os.execute((arg[-1] or 'lua') .. ' test/test_adapter.lua ' .. s)
        print((ok and 'ok      ' or 'FALLITO ') .. s); if not ok then ko = ko + 1 end
    end
    os.exit(ko == 0 and 0 or 1)
end
local scenario = arg[1]
local dir = (os.getenv('TMPDIR') or '/tmp') .. '/nemesi_prova_' .. scenario .. '_' .. os.time()
os.execute('mkdir -p ' .. dir .. ' && cp -r mod/NemesiZC ' .. dir .. '/')
local base = dir .. '/NemesiZC'

-- Oggetti finti ------------------------------------------------------------
local Ogg, conta = {}, 0
Ogg.__index = function(o, k) return rawget(Ogg, k) end
function Ogg:IsValid() return not self.distrutto end
function Ogg:GetFullName() assert(not self.distrutto, 'oggetto distrutto letto'); return self.percorso end
function Ogg:GetClass() return self.cl end
local function ogg(classe, campi)
    conta = conta + 1
    local o = setmetatable(campi or {}, Ogg)
    o.percorso = o.percorso or (classe .. ' /Game/Mappa.' .. classe .. '_' .. conta)
    o.cl = o.cl or setmetatable({ percorso = 'BlueprintGeneratedClass /Game/C/' .. classe .. '.' .. classe .. '_C' }, Ogg)
    return o
end
local function par(v) return { get = function() return v end } end
local function arr(t) return setmetatable({ ForEach = function(_, f) for i, v in ipairs(t) do if f(i, par(v)) then break end end end }, { __index = t }) end
local function mappa(t) return { ForEach = function(_, f) for _, c in ipairs(t) do f(par(c[1]), par(c[2])) end end } end
local function testo(s) return { ToString = function() return s end } end
local function tag(s) return { TagName = testo(s) } end
local function guid(n) return { A = n, B = 1, C = 2, D = -3 } end

-- API finta di UE4SS -------------------------------------------------------
local ora, azioni, cicli, hook, nuovi, tasti, stampe, finestre, mondo = 0, {}, {}, {}, {}, {}, {}, {}, {}
print_vero = print
print = function(s) stampe[#stampe + 1] = s end
os.time = function() return 1000000 + ora // 1000 end
FText, FName = testo, function(s) return s end
Key = setmetatable({}, { __index = function(_, k) return k end }); ModifierKey = { CONTROL = 'C', SHIFT = 'S' }
function RegisterKeyBind(k, m, f) if type(m) == 'function' then tasti[k] = m else tasti['CS' .. k] = f end end
function RegisterConsoleCommandHandler(n, f) tasti[n] = f end
function ExecuteInGameThread(f) f() end
function ExecuteInGameThreadWithDelay(ms, f) azioni[#azioni + 1] = { ora + ms, f } end
function LoopInGameThreadWithDelay(ms, f) cicli[#cicli + 1] = f end
function RegisterHook(p, f) if scenario == 'agganci_assenti' then error('funzione assente') end; hook[p] = f; return 1, 2 end
function UnregisterHook(p) hook[p] = nil end
function NotifyOnNewObject(c, f) nuovi[c] = f end
function FindFirstOf(n) for _, o in ipairs(mondo) do if o.tipo == n and not o.distrutto then return o end end end
function FindAllOf(n) local r = {}; for _, o in ipairs(mondo) do if o.tipo == n and not o.distrutto then r[#r + 1] = o end end; return r end
function LoadAsset() end
local W = { SetBrushColor = 0, SetPadding = 0, SetContent = 0, SetText = function(s, t) s.t = t:ToString() end, SetColorAndOpacity = function(s, c)
    c = c.SpecifiedColor; assert(c.B <= c.R and c.B <= c.G, 'colore tendente al blu') end, SetAnchors = 0, SetAlignment = 0, SetAutoSize = 0,
    AddToViewport = function(s) s.visibile = true; finestre[#finestre + 1] = s end, RemoveFromParent = function(s) s.visibile = false end }
function W.AddChildToCanvas(_, _) return ogg('Slot', W) end
function W.AddChildToVerticalBox() end
for k, v in pairs(W) do if v == 0 then W[k] = function() end end end
local nemica, mia = ogg('Team', { percorso = 'Class N' }), ogg('Team', { percorso = 'Class G' })
local roster, unita
local statici = {
    ['/Script/Bruno.Default__BrunoRosterStatics'] = ogg('S', { CreateAndRecruitCharacter = function(_, r, cl, set) assert(set.Source == 4); local a = unita('Recluta', mia); roster.l[#roster.l + 1] = { guid(99), a }; return a end }),
}
function StaticFindObject(p)
    if p:find('^/Script/UMG') then if scenario == 'finestra_rotta' then return nil end; return ogg('UMG') end
    if p:find('^/Game/') then return ogg('Classe', { percorso = 'BlueprintGeneratedClass ' .. p }) end
    return statici[p]
end
function StaticConstructObject() local o = ogg('W'); for k, v in pairs(W) do o[k] = v end; return o end

-- Mondo finto --------------------------------------------------------------
function unita(classe, sq, vita)
    local u = ogg(classe, { tipo = 'BitReactorGameCharacter', v = vita or 10, m = vita or 10 })
    local nome = ogg('Nome', { FirstName = testo(classe), LastName = testo('') })
    nome.SetFullName = function(s, a, b) s.FirstName, s.LastName = a, b end
    local set = ogg('BitReactorHealthSet', { FlatDamageReduction = { BaseValue = 0, CurrentValue = 0 }, MaxHealth = { BaseValue = u.m, CurrentValue = u.m }, Health = { BaseValue = u.v, CurrentValue = u.v } })
    local comp = ogg('Comp', { sq = sq, CharacterClass = { ClassTag = tag('Class.' .. classe) }, BP_GetOwnedGameplayTags = function() return { GameplayTags = arr({}) } end })
    comp.GetTeam = function(s) return s.sq end
    local date = {}
    u.AbilitySystemComponent = ogg('ASC', { SpawnedAttributes = arr({ set }), date = date, K2_GiveAbility = function() date[#date + 1] = 1 end,
        ActivatableAbilities = { Items = arr({ { Ability = ogg('GA_Di' .. classe) } }) } })
    u.set, u.comp = set, comp
    u.GetCharacterClassComponent = function() return comp end
    u.GetNameFragmentInstance = function() return nome end
    u.GetHealth = function() return set.Health.CurrentValue end
    u.GetMaxHealth = function() return set.MaxHealth.CurrentValue end
    u.K2_GetActorLocation = function() return { X = conta, Y = 0, Z = 0 } end
    u.nome = function() return nome.FirstName:ToString() .. ' ' .. nome.LastName:ToString() end
    mondo[#mondo + 1] = u
    return u
end
local gi = ogg('GI', { tipo = 'BrunoGameInstance', StrategyData = { StrategyTurn = 0, CurrentMissionID = guid(1), ActiveCampaigns = mappa({ { guid(77), 0 } }) } })
mondo[1] = gi
roster = ogg('Roster', { tipo = 'BrunoRosterManager', l = {} }); roster.RosterActors = { ForEach = function(_, f) mappa(roster.l):ForEach(f) end }
mondo[#mondo + 1] = roster
local eroe = unita('Eroe', mia); roster.l[1] = { guid(5), eroe }
mondo[#mondo + 1] = ogg('Tac', { tipo = 'TacticalGameState', EnemyTeam = nemica, PerformTeamSwitch = function(_, p) p.Actors[1].comp.sq = p.SwitchToTeam end })
local function passa(ms)
    local fine = ora + ms
    while ora < fine do
        ora = ora + 100
        for i = #azioni, 1, -1 do if azioni[i][1] <= ora then table.remove(azioni, i)[2]() end end
        if ora % 1000 == 0 then for _, f in ipairs(cicli) do f() end end
    end
end
local function registro() return table.concat(stampe) end
local function atteso(t) assert(registro():find(t, 1, true), 'manca nel registro: ' .. t) end
local function assente(t) assert(not registro():find(t, 1, true), 'non doveva comparire: ' .. t) end
local KH, AH, DH = '/Script/BitReactorGame.BRGameMissionActor:HandleOnUnitKilled', '/Script/BitReactorGame.TeamTurnTelemetryAggregator:OnUnitKilled', '/Script/BitReactorGame.TeamTurnTelemetryAggregator:OnUnitDamaged'
local function abilita(c) return ogg(c, { AbilityID = tag('None'), AbilityType = tag('None'), WeaponTypeTags = { GameplayTags = arr({}) }, DeathTypeOverrideTags = { GameplayTags = arr({}) } }) end
local function uccidi(m, b, i, ab, riapplica)
    b.set.Health.CurrentValue = 0
    local e = { Target = b, Instigator = i, InstigatorAbility = abilita(ab or 'GA_ThermalDetonator'), DamageReceived = 9, bWasCriticalDamage = false, bIsLoadGameReapply = riapplica or false }
    hook[KH](par(m), par(e)); hook[AH](par(m), par(e))
end
local turno = 0
local function missione(nemici, stesso)
    if not stesso then turno = turno + 1 end
    gi.StrategyData.StrategyTurn, gi.StrategyData.CurrentMissionID = turno, guid(turno + 10)
    local m = ogg('Missione', { tipo = 'BRGameMissionActor', PlayerTeam = mia, MissionStatus = 0, bIsMissionActorReady = false, bIsMissionEnding = false, bIsCurrentlyInEncounter = false })
    mondo[#mondo + 1] = m; nuovi['/Script/BitReactorGame.BRGameMissionActor'](m); passa(1000)
    m.MissionStatus, m.bIsMissionActorReady = 1, true
    local l = {}; for i, c in ipairs(nemici) do l[i] = unita(c, nemica) end
    passa(1000); m.bIsCurrentlyInEncounter = true; passa(1000)
    return m, l
end
local function chiudi(m, l) m.MissionStatus = 2; passa(2000); m.distrutto = true; for _, u in ipairs(l) do u.distrutto = true end; passa(1000) end
local function aperta() local w = finestre[#finestre]; return w and w.visibile end
local function campagna()
    package.path = base .. '/Scripts/?.lua;' .. package.path
    for _, f in ipairs({ '0000004D-00000001-00000002-FFFFFFFD' }) do local h = io.open(base .. '/salvataggi/' .. f .. '.json'); if h then local t = h:read('a'); h:close(); return require('core.json').leggi(t) end end
end

local fasi = { fase2 = 2, resa_senza_risposta = 5, aspetto = 5, feriti = 2, gradi_fase3 = 3, ricarica = 4, errori = 2, finestra_rotta = 5, agganci_assenti = 2, reclutamento = 6 }
local cfg = dofile(base .. '/Scripts/data/config.lua'); cfg.fase = fasi[scenario]; package.preload['data.config'] = function() return cfg end
local reg = dofile(base .. '/Scripts/data/regole.lua'); reg.probabilita_base = 1; reg.probabilita_indizio = 1; reg.probabilita_tradimento = 1
package.preload['data.regole'] = function() return reg end
dofile(base .. '/Scripts/main.lua')

-- Fino al ritorno: due o tre missioni vuote, poi quella con la nemesi in campo.
local function fino_al_ritorno()
    for _ = 1, 5 do
        local m, l = missione({ 'Trooper', 'Captain', 'Trooper', 'Trooper', 'Trooper', 'Trooper' })
        local _, n = registro():gsub('NEMESI IN CAMPO', '')
        if n > (fino or 0) then fino = n; return m, l end
        chiudi(m, l)
    end
    error('la nemesi non torna')
end
local T = {}
function T.fase2()
    atteso('Pronta')
    local m, l = missione({ 'Captain', 'Trooper' })
    uccidi(m, l[1], eroe); uccidi(m, l[2], eroe, 'GA_Rifle', true); uccidi(m, l[2], eroe, 'GA_Rifle'); uccidi(m, eroe, l[1])
    chiudi(m, l)
    atteso('categoria ufficiale'); atteso('attacco esplosivo'); atteso('(giocatore)'); atteso('nemici sconfitti 2'); atteso('ignorata'); atteso('CADUTO')
    atteso('GA_DiCaptain'); assente('ERRORE'); assert(not campagna(), 'la fase 2 non salva')
    tasti.CSF5(); tasti.CSF7(); assert(aperta()); tasti.F1(); assert(aperta()); tasti.F1(); passa(3000); assert(not aperta()); tasti.CSF6(); tasti.CSF8(); tasti.CSF9(); tasti.CSF10(); atteso('serve una missione con nemici'); atteso('serve una missione in corso'); tasti.nemesi('', { 'boh' })
    atteso('ora e Cacciatore'); atteso('PROVA dialogo'); assente('ERRORE')
end
function T.agganci_assenti() passa(30000); atteso('MOD DISATTIVATA: nessun aggancio'); tasti.CSF7(); assert(#finestre == 0) end
function T.errori()
    local m = missione({ 'Trooper' })
    for _ = 1, 9 do if hook[KH] then hook[KH](par(m), { get = function() error('dati illeggibili') end }) end end
    atteso('MOD DISATTIVATA: troppi errori'); assert(not hook[KH]); local n = #stampe; passa(5000); assert(#stampe == n)
end
function T.gradi_fase3()
    local m, l = missione({ 'Captain', 'Trooper' }); uccidi(m, l[1], eroe); chiudi(m, l); atteso('NUOVA NEMESI')
    for g = 1, 3 do
        m, l = fino_al_ritorno()
        local n = l[2]; if g == 1 then assert(n.set.FlatDamageReduction.CurrentValue == 2, 'corazza non applicata') end
        assert(n.nome() == campagna().stato.nemesi.nome); uccidi(m, n, eroe); chiudi(m, l)
    end
    atteso('UCCISA'); assert(#finestre == 0); assente('ERRORE'); assert(#campagna().stato.premi == 1)
end
function T.ricarica()
    local m, l = missione({ 'Captain' }); uccidi(m, l[1], eroe); chiudi(m, l)
    m, l = fino_al_ritorno()
    -- Ricarica a meta' missione: nessuna traccia.
    local prima = io.open(base .. '/salvataggi/0000004D-00000001-00000002-FFFFFFFD.json'):read('a')
    uccidi(m, l[2], eroe); m.distrutto = true; passa(2000); for _, u in ipairs(l) do u.distrutto = true end
    assert(prima == io.open(base .. '/salvataggi/0000004D-00000001-00000002-FFFFFFFD.json'):read('a')); atteso('interrotta')
    m, l = missione({ 'Trooper', 'Captain' }, true); uccidi(m, l[2], eroe); chiudi(m, l); assert(campagna().stato.nemesi.sconfitte == 1)
    -- Ricarica dopo la fine: il grado non sale due volte.
    m, l = missione({ 'Trooper', 'Captain' }, true); uccidi(m, l[2], eroe); chiudi(m, l); assert(campagna().stato.nemesi.sconfitte == 1); atteso('riportata')
    -- Nuova missione creata prima che la vecchia sparisca.
    m, l = missione({ 'Trooper' }); missione({ 'Trooper' }); atteso('la precedente non lascia tracce'); assente('ERRORE')
end
function T.resa_senza_risposta()
    local m, l = missione({ 'Captain' }); uccidi(m, l[1], eroe); chiudi(m, l)
    for g = 1, 3 do m, l = fino_al_ritorno(); passa(5000); tasti.F1(); passa(3000); uccidi(m, l[2], eroe); if g < 3 then chiudi(m, l) end end
    chiudi(m, l); assert(campagna().stato.nemesi, 'conclusa senza scelta')
    m, l = missione({ 'Trooper' }); assert(not campagna().stato.nemesi); chiudi(m, l); atteso('UCCISA'); assente('ERRORE')
end
function T.finestra_rotta()
    local m, l = missione({ 'Captain' }); uccidi(m, l[1], eroe); chiudi(m, l)
    for _ = 1, 3 do m, l = fino_al_ritorno(); uccidi(m, l[2], eroe); chiudi(m, l); passa(30000) end
    atteso('ERRORE finestra'); atteso('UCCISA'); assente('MOD DISATTIVATA')
end
function T.reclutamento()
    local m, l = missione({ 'Captain' }); uccidi(m, l[1], eroe); chiudi(m, l)
    local nome = campagna().stato.nemesi.nome
    for g = 1, 3 do
        m, l = fino_al_ritorno(); assert(aperta()); tasti.F2(); tasti.F1(); assert(aperta()); tasti.F1(); passa(3000)
        l[2].set.Health.CurrentValue = 2; hook[DH](par(m), par({ Target = l[2], Instigator = eroe })); passa(1000); assert(aperta(), 'manca il dialogo al 50%'); tasti.F1(); passa(3000)
        uccidi(m, l[2], eroe, 'GA_Melee')
        if g == 3 then
            assert(aperta()); m.MissionStatus = 2; passa(3000); assert(campagna().stato.nemesi, 'conclusa prima della scelta')
            m.distrutto = true; passa(1000); assert(not aperta()); passa(9000); assert(aperta(), 'la resa non si riapre alla base'); tasti.F4(); passa(1000)
            for _, u in ipairs(l) do u.distrutto = true end
        else assert(#campagna().stato.reclute == 0); chiudi(m, l) end
    end
    local c = campagna().stato.reclute[1]; assert(c and c.nome == nome and not c.arrivata); assert(#c.abilita > 0); atteso('reclutata')
    for _ = 1, 2 do m, l = missione({ 'Trooper' }); chiudi(m, l); passa(40000) end
    c = campagna().stato.reclute[1]; assert(c.arrivata, 'mai arrivata'); local attore = roster.l[2][2]; assert(attore.nome() == nome and #roster.l == 2)
    -- Rancore alto: indizi, poi tradimento.
    local p = base .. '/salvataggi/0000004D-00000001-00000002-FFFFFFFD.json'; local J = require('core.json')
    local a = campagna(); a.stato.reclute[1].rancore = 5; local h = io.open(p, 'w'); h:write(J.scrivi(a)); h:close()
    local tradita
    for _ = 1, 6 do
        local indizi = campagna().stato.reclute[1].indizi
        m, l = missione({ 'Trooper' })
        if registro():find('Tradimento: riuscito', 1, true) then tradita = true; assert(indizi >= 2); break end
        chiudi(m, l); passa(15000)
        if aperta() then tasti.F2(); passa(3000) end
    end
    atteso('abilita aggiunte 1 su 1'); assert(tradita, 'nessun tradimento'); assert(attore.comp.sq == nemica)
    tasti.F1(); tasti.F1(); passa(3000); assert(not aperta())
    uccidi(m, attore, eroe); assert(aperta()); tasti.F4(); assert(aperta(), 'la traditrice non si recluta di nuovo'); tasti.F1(); passa(3000); chiudi(m, l)
    assert(not campagna().stato.nemesi and #campagna().stato.reclute == 0); atteso('UCCISA'); assente('ERRORE')
end
function T.aspetto()
    cfg.aspetto = true
    local function veste(u)
        local function fr(tipo, posto_param, c) return ogg('CustomizationFragmentInstance' .. tipo, c) end
        local col = fr('MaterialColor', nil, { MaterialTarget = { MaterialParameterName = testo('PaintColor') }, SetColor = function(s, c) s.c = c end })
        local pelle = fr('MaterialColor', nil, { MaterialTarget = { MaterialParameterName = testo('SkinTone') }, SetColor = function(s, c) s.c = c end })
        local posto = fr('Slot', nil, { SlotNameTag = tag('Slot.Torso'), GetFragmentInstances = function() return arr({ col, pelle }) end, GetCustomizationPartDefinition = function() return ogg('Parte') end })
        u.GetCustomizationInstance = function() return ogg('CI', { GetFragmentInstances = function() return arr({ posto }) end, RefreshCustomization = function() u.rifatto = true end }) end
        local val = {}
        local mat = ogg('MI', { ScalarParameterValues = arr({}), Parent = ogg('MI', { ScalarParameterValues = arr({ { ParameterInfo = { Name = testo('BurnAmount') } }, { ParameterInfo = { Name = testo('Roughness') } } }) }) })
        u.Mesh = ogg('Mesh', { GetNumMaterials = function() return 1 end, GetMaterial = function() return mat end,
            CreateDynamicMaterialInstance = function() return ogg('MID', { K2_GetScalarParameterValue = function(_, p) return val[p] end, SetScalarParameterValue = function(_, p, v) val[p] = v end }) end })
        u.K2_GetComponentsByClass = function() return arr({ u.Mesh }) end
        return col, pelle, val
    end
    statici['/Script/Engine.SkeletalMeshComponent'] = ogg('Classe')
    local m, l = missione({ 'Trooper' }); tasti.CSF9(); atteso('su 0 parti')   -- un nemico senza nulla da cambiare non rompe niente
    local col, pelle, val = veste(l[1]); tasti.CSF9(); tasti.CSF9()
    assert(col.c and not pelle.c and l[1].rifatto and val.BurnAmount > 0 and not val.Roughness)
    atteso('pezzo Slot.Torso'); atteso('BurnAmount'); assert(l[1].set.Health.CurrentValue == 10); chiudi(m, l)
    -- La nemesi ricorda chi l'ha battuta e commenta chi abbatte.
    m, l = missione({ 'Captain' }); uccidi(m, l[1], eroe); chiudi(m, l); assert(campagna().stato.nemesi.memoria.operativo == 'Eroe')
    m, l = fino_al_ritorno(); atteso('DIALOGO motto'); passa(5000); tasti.F1(); passa(3000); assert(not aperta())
    uccidi(m, eroe, l[2]); atteso('DIALOGO abbatte'); passa(3500); assert(not aperta()); chiudi(m, l)
    local x = campagna().stato.nemesi.memoria; assert(x.caduto == 'Eroe' and x.sfuggita and not x.operativo); assente('ERRORE')
end
function T.feriti()
    cfg.feriti = true
    local TH = '/Script/BitReactorGame.TeamTurnTelemetryAggregator:OnTeamTurnStarted'
    local stat = ogg('SU', { IsUnitDowned = function(_, a) return a.giu == true end, IsUnitDead = function(_, a) return a.morto == true end })
    statici['/Script/BitReactorGame.Default__BitReactorGameStatics_Unit'] = stat
    local function at(v) return { BaseValue = v, CurrentValue = v } end
    local function combatte(u, x)
        local cs = ogg('BitReactorCombatSet', { MovementPerAP = at(800), ActionPoints = at(2), MovementActionPoints = at(1), SpecialActionPoints = at(1) })
        u.AbilitySystemComponent.SpawnedAttributes = arr({ u.set, cs }); u.x = x; u.K2_GetActorLocation = function() return { X = u.x, Y = 0, Z = 0 } end
        return cs
    end
    local amico = unita('Amico', mia); local a, b = combatte(eroe, 0), combatte(amico, 5000)
    local m, l = missione({ 'Trooper' }); passa(2000); assert(not aperta())
    eroe.giu = true; passa(2000); atteso('A TERRA'); assert(a.MovementPerAP.CurrentValue == 800 and not aperta())
    eroe.giu = false; passa(1000); assert(aperta()); assert(a.MovementPerAP.CurrentValue == 400 and a.ActionPoints.CurrentValue == 0); passa(5000); assert(not aperta())
    assert(a.MovementPerAP.BaseValue == 800, 'il valore di base non si tocca'); assert(b.ActionPoints.CurrentValue == 2 and b.MovementPerAP.CurrentValue == 800)
    -- Turno nemico: niente. Turno mio, con un compagno accanto: passo migliore, mai sommato.
    a.ActionPoints = at(2); hook[TH](par(m), par(nemica)); passa(1000); assert(a.ActionPoints.CurrentValue == 2)
    amico.x = 200; hook[TH](par(m), par(mia)); passa(1000); assert(a.MovementPerAP.CurrentValue == 600 and a.ActionPoints.CurrentValue == 0)
    amico.x = 5000; for _ = 1, 3 do hook[TH](par(m), par(mia)); passa(1000) end; assert(a.MovementPerAP.CurrentValue == 400)
    chiudi(m, l); assert(a.MovementPerAP.CurrentValue == 800, 'a fine missione torna normale')
    -- Tasto di prova: ferisce e guarisce. Morto: nessun effetto.
    cfg.feriti = false; a.ActionPoints = at(2); m, l = missione({ 'Trooper' }); tasti.CSF10(); atteso('FERITO'); tasti.CSF10(); atteso('guarito'); assert(a.MovementPerAP.CurrentValue == 800 and b.MovementPerAP.CurrentValue == 800)
    cfg.feriti = true; passa(6000); eroe.giu = true; passa(2000); eroe.giu = false; eroe.morto = true; passa(2000); assert(a.MovementPerAP.CurrentValue == 800); chiudi(m, l)
    eroe.morto = false; stat.IsUnitDowned = function() error('no') end; m, l = missione({ 'Trooper' }); passa(3000); atteso('non dice chi e a terra'); chiudi(m, l); assente('ERRORE')
end
local ok, e = xpcall(T[scenario], debug.traceback)
if not ok then io.stderr:write(e, '\n--- registro ---\n', registro():sub(-3500), '\n') end
os.execute('rm -r ' .. dir)
os.exit(ok and 0 or 1)
