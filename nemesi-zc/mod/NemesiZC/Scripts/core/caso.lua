-- Numeri casuali con seme salvato nello stato: stesso stato, stessi esiti.
local C = {}
function C.numero(s)
    s.seme = (s.seme * 48271) % 2147483647
    return s.seme / 2147483647
end
function C.intero(s, a, b) return a + math.floor(C.numero(s) * (b - a + 1)) end
function C.uno_di(s, lista) return lista[C.intero(s, 1, #lista)] end
function C.seme_valido(n)
    n = math.floor(math.abs(tonumber(n) or 1)) % 2147483647
    return n == 0 and 1 or n
end
return C
