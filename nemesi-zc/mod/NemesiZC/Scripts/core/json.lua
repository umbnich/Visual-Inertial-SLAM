-- JSON minimo. I file salvati sono letti come dati, mai eseguiti.
local J = {}
local ESC = { ['"'] = '\\"', ['\\'] = '\\\\', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
local function testo(s)
    return '"' .. s:gsub('[%c"\\]', function(c) return ESC[c] or string.format('\\u%04x', c:byte()) end) .. '"'
end
function J.scrivi(v, rientro)
    rientro = rientro or ''
    local t = type(v)
    if t == 'nil' then return 'null' end
    if t == 'boolean' then return tostring(v) end
    if t == 'string' then return testo(v) end
    if t == 'number' then
        assert(v == v and v ~= math.huge and v ~= -math.huge, 'numero non valido')
        return math.type(v) == 'integer' and tostring(v) or string.format('%.14g', v)
    end
    assert(t == 'table', 'tipo non salvabile: ' .. t)
    local dentro, p = rientro .. '  ', {}
    if #v > 0 or next(v) == nil then
        for _, x in ipairs(v) do p[#p + 1] = dentro .. J.scrivi(x, dentro) end
        if #p == 0 then return '[]' end
        return '[\n' .. table.concat(p, ',\n') .. '\n' .. rientro .. ']'
    end
    local k = {}
    for n in pairs(v) do assert(type(n) == 'string', 'chiave non valida'); k[#k + 1] = n end
    table.sort(k)
    for _, n in ipairs(k) do p[#p + 1] = dentro .. testo(n) .. ': ' .. J.scrivi(v[n], dentro) end
    return '{\n' .. table.concat(p, ',\n') .. '\n' .. rientro .. '}'
end
function J.leggi(s)
    local i, valore = 1, nil
    local function salta() i = s:find('%S', i) or #s + 1 end
    local function errore(m) error('JSON, posizione ' .. i .. ': ' .. m, 0) end
    local function stringa()
        local r = {}
        i = i + 1
        while true do
            local c = s:sub(i, i)
            if c == '' then errore('testo non chiuso') end
            if c == '"' then i = i + 1; return table.concat(r) end
            if c == '\\' then
                local d = s:sub(i + 1, i + 1)
                if d == 'u' then
                    local h = tonumber(s:sub(i + 2, i + 5), 16) or errore('unicode')
                    r[#r + 1] = utf8.char(h); i = i + 6
                else
                    r[#r + 1] = ({ n = '\n', r = '\r', t = '\t', b = '\b', f = '\f' })[d] or d; i = i + 2
                end
            else r[#r + 1] = c; i = i + 1 end
        end
    end
    function valore()
        salta()
        local c = s:sub(i, i)
        if c == '"' then return stringa() end
        if c == '{' or c == '[' then
            local r, oggetto, fine = {}, c == '{', c == '{' and '}' or ']'
            i = i + 1; salta()
            if s:sub(i, i) == fine then i = i + 1; return r end
            while true do
                if oggetto then
                    salta(); if s:sub(i, i) ~= '"' then errore('chiave attesa') end
                    local k = stringa(); salta()
                    if s:sub(i, i) ~= ':' then errore('":" atteso') end
                    i = i + 1; r[k] = valore()
                else r[#r + 1] = valore() end
                salta()
                local d = s:sub(i, i); i = i + 1
                if d == fine then return r end
                if d ~= ',' then errore('"," atteso') end
            end
        end
        for k, v in pairs({ ['true'] = true, ['false'] = false }) do
            if s:sub(i, i + #k - 1) == k then i = i + #k; return v end
        end
        if s:sub(i, i + 3) == 'null' then i = i + 4; return nil end
        local n = s:match('^-?[%d.]+[eE]?[+-]?%d*', i)
        if not n or not tonumber(n) then errore('valore non valido') end
        i = i + #n
        return math.tointeger(tonumber(n)) or tonumber(n)
    end
    local r = valore()
    salta(); if i <= #s then errore('testo in eccesso') end
    return r
end
return J
