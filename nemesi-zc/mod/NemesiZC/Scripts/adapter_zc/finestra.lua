-- Finestra nera creata dalla mod. Se non si apre, la mod continua con la scelta neutra.
local G = require('adapter_zc.gioco')
local F = {}
local NERO, GRIGIO = { R = 0.008, G = 0.008, B = 0.008, A = 0.96 }, { R = 0.05, G = 0.05, B = 0.05, A = 0.96 }
local BIANCO, SABBIA = { R = 0.86, G = 0.85, B = 0.82, A = 1 }, { R = 0.62, G = 0.55, B = 0.42, A = 1 }
function F.crea(config, log, dopo)
    local X = { coda = {}, attuale = nil, n = 0 }
    local function nuovo(classe, dentro)
        local c = StaticFindObject('/Script/UMG.' .. classe)
        assert(G.valido(c), 'classe UMG assente: ' .. classe)
        X.n = X.n + 1
        local o = StaticConstructObject(c, dentro, FName('NemesiZC_' .. classe .. '_' .. X.n))
        assert(G.valido(o), 'non creato: ' .. classe)
        return o
    end
    local function disegna(titolo, righe)
        local gi = FindFirstOf('BrunoGameInstance'); assert(G.valido(gi), 'istanza di gioco assente')
        local w = nuovo('UserWidget', gi); local albero = nuovo('WidgetTree', w); w.WidgetTree = albero
        local tela = nuovo('CanvasPanel', albero); albero.RootWidget = tela
        local bordo, fondo, colonna = nuovo('Border', albero), nuovo('Border', albero), nuovo('VerticalBox', albero)
        bordo:SetBrushColor(GRIGIO); bordo:SetPadding({ Left = 2, Top = 2, Right = 2, Bottom = 2 })
        fondo:SetBrushColor(NERO); fondo:SetPadding({ Left = 28, Top = 20, Right = 28, Bottom = 20 })
        local posto = tela:AddChildToCanvas(bordo)
        posto:SetAnchors({ Minimum = { X = 0.5, Y = 0.7 }, Maximum = { X = 0.5, Y = 0.7 } })
        posto:SetAlignment({ X = 0.5, Y = 0.5 }); posto:SetAutoSize(true)
        bordo:SetContent(fondo); fondo:SetContent(colonna)
        for i = 0, #righe do
            local t = nuovo('TextBlock', albero)
            t:SetText(FText(i == 0 and titolo or righe[i]))
            t:SetColorAndOpacity({ SpecifiedColor = i == 0 and SABBIA or BIANCO, ColorUseRule = 0 })
            G.prova(function() t.WrapTextAt = 820.0 end)
            colonna:AddChildToVerticalBox(t)
        end
        w:AddToViewport(1000)
        return w
    end
    local function togli(w) if G.valido(w) then G.prova(function() w:RemoveFromParent() end) end end
    local prossimo
    local function mostra(v)
        local righe = { v.d.testo, ' ' }
        for i, c in ipairs(v.d.scelte) do righe[#righe + 1] = '[' .. config.tasti_scelta[i] .. ']  ' .. c.testo end
        log('DIALOGO', v.d.momento, '|', v.d.testo)
        local ok, w = pcall(disegna, v.d.titolo, righe)
        if not ok then
            log('ERRORE finestra:', w); X.attuale = nil
            v.fatto(nil); return prossimo()
        end
        v.w = w; X.attuale = v
        if v.d.durata then dopo(v.d.durata, function() X.salta(v) end) end
    end
    function prossimo() local v = table.remove(X.coda, 1); if v then mostra(v) end end
    -- fatto(indice) riceve nil se la finestra non si e' potuta aprire o e' stata chiusa.
    function X.apri(d, fatto)
        local v = { d = d, fatto = fatto }
        if X.attuale then X.coda[#X.coda + 1] = v else mostra(v) end
    end
    -- Chiude una frase senza scelte, da sola o con il primo tasto.
    function X.salta(v)
        if X.attuale ~= v or v.chiusa then return end
        v.chiusa = true; togli(v.w); X.attuale = nil; v.fatto(nil); prossimo()
    end
    function X.scegli(i)
        local v = X.attuale
        if v and v.d.durata then if i == 1 then X.salta(v) end; return end
        if not v or v.chiusa or not v.d.scelte[i] then return end
        v.chiusa = true; togli(v.w); v.fatto(i)
        local ok, w = pcall(disegna, v.d.titolo, { v.d.scelte[i].risposta })
        v.w = ok and w or nil
        dopo(2500, function() togli(v.w); if X.attuale == v then X.attuale = nil; prossimo() end end)
    end
    function X.chiudi()
        local v, coda = X.attuale, X.coda
        X.attuale, X.coda = nil, {}
        if v then togli(v.w); if not v.chiusa then v.fatto(nil) end end
        for _, c in ipairs(coda) do c.fatto(nil) end
    end
    return X
end
return F
