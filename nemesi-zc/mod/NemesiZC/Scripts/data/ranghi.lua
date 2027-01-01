-- Parole cercate (in minuscolo) nella classe e nei tag del nemico. Ipotesi da correggere con il registro.
-- L'ordine conta: trama e boss prima, cosi' non diventano mai nemesi. Chi non combacia resta 'comune'.
return {
    { categoria = 'boss', parole = { 'boss' } },
    { categoria = 'trama', parole = { 'essential', 'unique', 'hero', 'narrative', 'named' } },
    { categoria = 'ufficiale', parole = { 'officer', 'captain', 'commander', 'sergeant', 'lieutenant' } },
    { categoria = 'elite', parole = { 'elite', 'veteran', 'commando', 'brute' } },
}
