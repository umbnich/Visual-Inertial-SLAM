-- Testi mostrati nel registro e numeri usati sulle statistiche.
return {
    corazza = { nome = 'Corazza antiesplosione', debolezza = 'Le giunture cedono da vicino.', riduzione_danno = 2, vita = 0.25 },
    fumogeni = { nome = 'Fumogeni e riparo', debolezza = 'Chi si nasconde nel fumo non vede arrivare nessuno.', vita = 0.15 },
    contrattacco = { nome = 'Contrattacco ravvicinato', debolezza = 'A distanza non ha risposta.', vita = 0.15 },
    guardie = { nome = 'Due guardie ai lati', debolezza = 'Stanno troppo vicine: una sola esplosione basta.', numero = 2, vita_guardie = 0.15 },
    congegno = { nome = 'Congegno contro la Forza', debolezza = 'Il congegno è inutile contro un buon tiratore.', vita = 0.15 },
    squadra = { numero = 3, vita_guardie = 0.15 },
}
