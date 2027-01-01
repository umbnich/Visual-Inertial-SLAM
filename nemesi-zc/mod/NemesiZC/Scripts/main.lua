-- Nemesi ZC. Avvio, agganci e protezioni. Le regole stanno in core/, i testi e i numeri in data/.
local VERSIONE = '0.3.0'
local sorgente = debug.getinfo(1, 'S').source:gsub('^@', ''):gsub('\\', '/')
local cartella = sorgente:match('^(.*)/[Ss]cripts/[^/]*$') or '.'
package.path = cartella .. '/Scripts/?.lua;' .. package.path

local registro = require('adapter_zc.registro'); registro.apri(cartella)
local log = registro.scrivi
log('Nemesi ZC ' .. VERSIONE .. ' | ' .. _VERSION .. ' | cartella ' .. (cartella:gsub('([/\\]Users[/\\])[^/\\]+', '%1<utente>')))

local attiva, errori, agganci, partita, finestra, config = true, 0, {}, nil, nil, nil
local function disattiva(motivo)
    if not attiva then return end
    attiva = false
    log('MOD DISATTIVATA:', motivo)
    for _, a in ipairs(agganci) do pcall(UnregisterHook, a.percorso, a.pre, a.post) end
    if finestra then pcall(finestra.chiudi) end
end
-- Ogni funzione chiamata dal gioco passa di qui: un errore Lua non esce mai dalla mod.
local function protetto(nome, f)
    return function(...)
        if not attiva then return end
        local ok, e = xpcall(f, debug.traceback, ...)
        if not ok then
            errori = errori + 1
            log('ERRORE in', nome .. ':', e)
            if errori >= (config and config.errori_massimi or 5) then disattiva('troppi errori') end
        end
    end
end
local function dopo(ms, f)
    f = protetto('azione ritardata', f)
    if ExecuteInGameThreadWithDelay then ExecuteInGameThreadWithDelay(ms, f)
    else ExecuteWithDelay(ms, function() ExecuteInGameThread(f) end) end
end
local function ripeti(ms, f)
    f = protetto('battito', f)
    if LoopInGameThreadWithDelay then LoopInGameThreadWithDelay(ms, f)
    else LoopAsync(ms, function() ExecuteInGameThread(f); return not attiva end) end
end

local function avvia()
    local D = {}
    for _, n in ipairs({ 'config', 'regole', 'nomi', 'contromisure', 'attacchi', 'ranghi', 'effetti_gioco', 'dialoghi', 'aspetto', 'feriti' }) do D[n] = require('data.' .. n) end
    config = D.config
    assert(math.type(config.fase) == 'integer' and config.fase >= 2 and config.fase <= 6, 'config.fase deve essere un intero da 2 a 6')
    log('Fase attiva:', config.fase)
    local K = require('core.nemesi').crea(D)
    local V = require('core.dialoghi').crea(D, K)
    local contromisure = require('adapter_zc.contromisure').crea(D, log)
    local aspetto = require('adapter_zc.aspetto').crea(D, log)
    finestra = require('adapter_zc.finestra').crea(config, log, dopo)
    partita = require('adapter_zc.partita').crea({ D = D, K = K, V = V, log = log, dopo = dopo, finestra = finestra,
        contromisure = contromisure, aspetto = aspetto, feriti = require('adapter_zc.feriti').crea(D, log, dopo, finestra), reclute = require('adapter_zc.reclute').crea(D, log, contromisure, aspetto),
        archivio = require('adapter_zc.archivio').crea(cartella, log), viva = function() return attiva end })

    local function aggancia(percorso, f)
        local ok, pre, post = pcall(RegisterHook, percorso, f)
        if ok then agganci[#agganci + 1] = { percorso = percorso, pre = pre, post = post } end
        log(ok and 'Aggancio riuscito:' or 'Aggancio NON riuscito:', percorso, ok and '' or pre)
        return ok
    end
    local viste = {}
    local function evento(nome, f)
        return protetto(nome, function(_, dati)
            if not viste[nome] then viste[nome] = true; log('Primo evento ricevuto da', nome) end
            f(dati:get())
        end)
    end
    local BR = '/Script/BitReactorGame.'
    local function installa(volta)
        -- Due vie per la stessa morte: la partita scarta i doppioni.
        local a = aggancia(BR .. 'BRGameMissionActor:HandleOnUnitKilled', protetto('HandleOnUnitKilled', function(contesto, dati)
            if not partita.m then partita.missione(contesto:get()) end
            if not viste.a then viste.a = true; log('Primo evento ricevuto da BRGameMissionActor:HandleOnUnitKilled') end
            partita.uccisione(dati:get())
        end))
        local b = aggancia(BR .. 'TeamTurnTelemetryAggregator:OnUnitKilled', evento('TeamTurnTelemetryAggregator:OnUnitKilled', partita.uccisione))
        if not (a or b) then
            if volta >= 5 then return disattiva('nessun aggancio per la morte dei nemici') end
            return dopo(3000, function() installa(volta + 1) end)
        end
        if not aggancia(BR .. 'TeamTurnTelemetryAggregator:OnUnitDamaged', evento('TeamTurnTelemetryAggregator:OnUnitDamaged', partita.danno)) then
            log('Senza i danni: niente "mai colpito" e niente dialogo al 50%')
        end
        aggancia(BR .. 'TeamTurnTelemetryAggregator:OnTeamTurnStarted', evento('TeamTurnTelemetryAggregator:OnTeamTurnStarted', partita.turno))
    end
    installa(1)
    NotifyOnNewObject(BR .. 'BRGameMissionActor', protetto('nuova missione', function(o) partita.missione(o) end))
    if config.fase >= 5 then
        NotifyOnNewObject('/Script/Bruno.BrunoRosterManager', protetto('base', function() dopo(20000, partita.alla_base) end))
    end
    dopo(1000, function() local m = FindFirstOf('BRGameMissionActor'); if m then partita.missione(m) end end)
    ripeti(1000, partita.battito)

    local function tasto(nome, modificatori, f)
        local k = Key[nome]
        if not k then return log('Tasto sconosciuto in config.lua:', nome) end
        f = protetto('tasto ' .. nome, f)
        local g = function() ExecuteInGameThread(f) end
        if modificatori then RegisterKeyBind(k, modificatori, g) else RegisterKeyBind(k, g) end
    end
    for i, t in ipairs(config.tasti_scelta) do tasto(t, nil, function() finestra.scegli(i) end) end
    local cs, tp = { ModifierKey.CONTROL, ModifierKey.SHIFT }, config.tasti_prova
    tasto(tp.crea, cs, function() partita.prova_crea() end)
    tasto(tp.grado, cs, function() partita.prova_grado() end)
    tasto(tp.dialogo, cs, function() partita.prova_dialogo() end)
    tasto(tp.stato, cs, function() partita.prova_stato() end)
    tasto(tp.aspetto, cs, function() partita.prova_aspetto() end)
    tasto(tp.ferito, cs, function() partita.prova_ferito() end)
    pcall(RegisterConsoleCommandHandler, 'nemesi', function(_, p)
        local c, v = p[1], p[2]
        local f = ({ crea = function() partita.prova_crea(v) end, grado = function() partita.prova_grado(math.tointeger(tonumber(v))) end,
            dialogo = function() partita.prova_dialogo(v) end, stato = function() partita.prova_stato() end, aspetto = function() partita.prova_aspetto() end, ferito = function() partita.prova_ferito() end })[c]
        ExecuteInGameThread(protetto('console', f or function() log('Comandi: nemesi crea|grado|dialogo|stato|aspetto|ferito') end))
        return true
    end)
    log('Pronta')
end
local ok, e = xpcall(avvia, debug.traceback)
if not ok then log('ERRORE di avvio:', e); disattiva('avvio non riuscito') end
