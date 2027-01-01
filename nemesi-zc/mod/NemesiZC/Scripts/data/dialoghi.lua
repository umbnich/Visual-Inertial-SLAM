-- Segnaposto: {nome} {come} {ricordo} {cicatrice} {grado}
return {
    attacchi = {
        esplosivo = { come = "con un'esplosione", ricordo = 'Lo scoppio lo sento ancora, quando c\'è silenzio.' },
        cecchino = { come = 'da lontano, con un colpo solo', ricordo = 'Non ho visto chi sparava. Ho visto solo il cielo.' },
        corpo_a_corpo = { come = 'da vicino, guardandomi in faccia', ricordo = 'Ricordo il tuo respiro, prima del colpo.' },
        fiancheggiamento = { come = 'prendendomi di lato', ricordo = 'Guardavo avanti. Tu eri già altrove.' },
        forza = { come = 'con la Forza', ricordo = 'Una mano invisibile. Nessuna arma da incolpare.' },
        fuoco = { come = 'a colpi di blaster', ricordo = 'Ho contato i colpi. Poi ho smesso di contare.' },
        sconosciuto = { come = 'senza nemmeno voltarti', ricordo = 'Di quel giorno ricordo solo la fine.' },
    },
    momenti = {
        ritorno = {
            titolo = '{nome} · {grado}',
            testi = {
                "Mi hai battuto {come}. Ho avuto tempo per pensarci.",
                "{ricordo} Oggi lo racconto a te.",
                "Guarda bene: {cicatrice}. È la tua firma.",
                "Credevi bastasse vincermi {come}. Non bastava.",
                "Ti cerco da allora. {ricordo}",
                "Questa storia l'hai aperta tu, {come}. La chiudo io.",
            },
            scelte = {
                { id = 'riconosci', testo = 'Mi ricordo di te. Combattevi bene.', risposta = 'Allora sai cosa ti aspetta.', rispetto = 1 },
                { id = 'provoca', testo = 'Ti ho già battuto una volta.', risposta = 'Una. Contale bene.', rancore = 1 },
                { id = 'taci', testo = '(Non rispondere)', risposta = 'Il silenzio. Va bene anche quello.' },
            },
        },
        meta = {
            titolo = '{nome}, sotto pressione',
            testi = {
                "Di nuovo. Come quando mi hai battuto {come}.",
                "{ricordo} Stavolta resto in piedi.",
                "Ho già perso sangue per te. Conosco la quantità.",
                "L'altra volta è finita {come}. Questa la decido io.",
                "Fa meno male, la seconda volta. {ricordo}",
            },
            scelte = {
                { id = 'tregua', testo = 'Puoi fermarti qui.', risposta = 'Non oggi. Ma ho sentito.', rispetto = 1 },
                { id = 'incalza', testo = 'Non fermatevi. Sta cedendo.', risposta = 'Vieni a vedere quanto.', rancore = 1 },
            },
        },
        resa = {
            titolo = '{nome} è a terra',
            testi = {
                "Basta. Una volta {come}, ora così. Decidi tu.",
                "{ricordo} Adesso è peggio: adesso ti vedo.",
                "Non ho altre contromisure. Ho finito le idee prima del sangue.",
                "Tre volte. Guarda: {cicatrice}. Non mi è servito a niente.",
                "Sai già come si fa: {come}. Oppure parla.",
            },
            scelte = {
                uccidi = { testo = 'Finisce qui.', risposta = 'Giusto. Tieni la mia arma.' },
                lascia = { testo = 'Vattene. Non tornare.', risposta = 'Non saprei dove tornare.' },
                interroga = { testo = 'Dimmi chi verrà dopo di te.', risposta = 'Qualcuno di più giovane. Ti dico dove guardare.' },
                recluta = { testo = 'Mi serve chi sa rialzarsi.', risposta = 'Dammi tempo. Poi verrò io.' },
            },
        },
        indizio = {
            titolo = 'Qualcosa non torna',
            testi = {
                "{nome} ha pulito l'arma due volte. Guardava la tua porta.",
                "Manca un comunicatore. {nome} dice di non saperne nulla.",
                "{nome} ha chiesto i turni di guardia. Solo i tuoi.",
                "Qualcuno ha sentito {nome} parlare nel sonno: «{ricordo}»",
                "{nome} non mangia più con gli altri. Si tocca la cicatrice: {cicatrice}.",
            },
            scelte = {
                { id = 'affronta', testo = 'Parlane, a quattr\'occhi.', risposta = 'Ti ascolta fino in fondo. È già qualcosa.', rancore = -1 },
                { id = 'ignora', testo = 'Lascia correre.', risposta = 'Nessuno dice altro.' },
                { id = 'minaccia', testo = 'Fai capire che la fiducia è finita.', risposta = 'Annuisce. Troppo in fretta.', rancore = 1 },
            },
        },
    },
}
