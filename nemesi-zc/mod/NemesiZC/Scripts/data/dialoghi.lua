-- Testi originali. Segnaposto: {nome} {come} {ricordo} {cicatrice} {grado} {motto}
-- {operativo} = chi l'ha sconfitta l'ultima volta; {caduto} = il tuo operativo che ha abbattuto.
-- Una frase con {operativo} o {caduto} esce solo se quel nome e' noto.
-- Ogni frase viene pescata da: momenti (valgono per tutti), voci (carattere), attacchi (come l'hai battuta),
-- memoria (cosa e' successo l'ultima volta).
return {
    -- Quanto spesso, se c'e' un ricordo preciso, parla di quello.
    probabilita_memoria = 0.6,

    voci = {
        orgoglio = {
            motti = { 'Impara il mio nome. Sarà l\'ultimo che dici.', 'In ginocchio, stavolta, ci vai tu.' },
            abbatte = { 'Uno in meno. Guardami, mentre li conto.', 'Questo era il tuo migliore? Mandami il prossimo.' },
            ritorno = {
                "Mi hanno chiesto chi mi ha ridotto così. Ho risposto: un cadavere che ancora cammina.",
                "Hai vinto una volta e ci hai costruito una leggenda. Sono qui per la correzione.",
                "Nessuno mi batte {come} e poi invecchia.",
            },
            meta = { "Questo non è cedere. È prendere la rincorsa.", "Goditela. Una ferita mia vale più di tutte le tue vittorie." },
            resa = { "Non abbasso gli occhi. Se vuoi farlo, fallo guardandomi.", "Tre volte. Nessun altro può dirlo. Nessun altro lo dirà." },
            ultime = 'Il mio nome. Dillo. Almeno tu.',
        },
        pazienza = {
            motti = { 'Io so aspettare. Tu hai finito il tempo.', 'Un giorno alla volta. Oggi è il tuo.' },
            abbatte = { 'Uno. Con calma.', 'Senti quanto è diventato silenzioso?' },
            ritorno = {
                "Ogni mattina il tuo volto davanti agli occhi. Ogni mattina ho detto: non ancora.",
                "Potevo colpirti nel sonno. Ho preferito che mi vedessi arrivare.",
                "Il dolore è passato presto. L'attesa, quella l'ho tenuta stretta.",
            },
            meta = { "Ho aspettato troppo per avere fretta di morire.", "Continua. Più ti stanchi, più mi avvicino." },
            resa = { "Ecco. Era questo che aspettavo, forse. Solo che finisse.", "Ho tutto il tempo del mondo. Tu decidi quanto ne resta." },
            ultime = 'Non ancora... no. Adesso sì.',
        },
        onore = {
            motti = { 'Un debito si paga in piedi.', 'Arma in pugno. Oggi nessuno muore di spalle.' },
            abbatte = { 'Ha combattuto bene. Ricordalo così.', 'Una vita per la mia sconfitta. Il conto non è ancora pari.' },
            ritorno = {
                "Mi hai tolto la vittoria, non la parola. Avevo giurato di tornare.",
                "I miei hanno già pianto la mia morte. Tu no: tu guardavi l'orizzonte. Si vede.",
                "Porto {cicatrice}. Non la nascondo. Chi ti affronta deve sapere cosa rischia.",
            },
            meta = { "Bene. Così. Non osare trattenerti.", "Se cado, che sia contro qualcuno che ne valeva la pena." },
            resa = { "Ho pagato fin dove potevo. Il resto lo decidi tu.", "Ti cedo l'arma. Non l'ho mai fatto con nessuno." },
            ultime = 'Debito... saldato.',
        },
        ferocia = {
            motti = { 'Sangue per sangue. Comincio io.', 'Ti sento respirare. Ancora per poco.' },
            abbatte = { 'URLA PIÙ FORTE! Non ti sentono!', 'Ne voglio un altro. Ne voglio un altro!' },
            ritorno = {
                "Mi hanno ricucito tre volte. Ho strappato i punti tre volte. Volevo sentirla aperta, fino a oggi.",
                "Dovevi guardare se respiravo ancora. DOVEVI GUARDARE.",
                "Sai che sapore ha la polvere, quando nessuno torna a cercarti? Adesso te lo insegno.",
            },
            meta = { "Ancora! È questo che chiamo vivere!", "È mio, questo sangue? Bene. Ora tocca al tuo." },
            resa = { "Fallo! Cosa aspetti? FALLO!", "Le gambe non vanno più. Le mani sì. Avvicinati e vedrai." },
            ultime = 'Ci... rivediamo... all\'inferno.',
        },
        calcolo = {
            motti = { 'Ho già visto come finisce.', 'Ogni tua mossa ha un prezzo. Oggi riscuoto.' },
            abbatte = { 'Come previsto.', 'Hai perso il pezzo sbagliato.' },
            ritorno = {
                "Ho rivisto quello scontro quattrocento volte. In trecentonovantanove muori tu.",
                "L'altra volta mi hai battuto {come}. Ho preso appunti.",
                "Proteggi sempre lo stesso lato. Non te l'ha mai detto nessuno? Peccato.",
            },
            meta = { "Interessante. Questo non era nei calcoli.", "Una variabile. Sei solo una variabile." },
            resa = { "Ho considerato tutto. Tranne te. Sempre tranne te.", "Le probabilità dicono che spari. Sorprendimi." },
            ultime = 'Quattrocento... e uno.',
        },
    },

    -- come = completa "Mi hai battuto ..."; ricordo = frase intera.
    attacchi = {
        esplosivo = { come = 'con un\'esplosione', ricordo = 'Sento ancora fischiare le orecchie, quando c\'è silenzio.',
            ritorno = { "Le granate hanno un difetto: non controllano se respiri ancora.", "Hai fatto saltare in aria tutto. Tutto, tranne me." },
            meta = { "Niente bombe, oggi? Hai finito il coraggio a distanza?" } },
        cecchino = { come = 'da lontano, con un colpo solo', ricordo = 'Non ho sentito lo sparo. Solo il cielo che si girava.',
            ritorno = { "Un colpo solo, da un tetto. Sei tu che avevi paura, non io.", "Da quel giorno guardo ogni finestra. Oggi ci ho trovato te." },
            meta = { "Da vicino tremi. Da lontano non si vedeva." } },
        corpo_a_corpo = { come = 'da vicino, guardandomi in faccia', ricordo = 'Ricordo il tuo respiro, un attimo prima del colpo.',
            ritorno = { "Eravamo così vicini che ti ho imparato a memoria.", "Mi hai finito con le tue mani. Almeno tu hai avuto la decenza di guardare." },
            meta = { "Vieni più vicino. Come l'altra volta. Coraggio." } },
        fiancheggiamento = { come = 'prendendomi di lato', ricordo = 'Guardavo avanti. Tu eri già altrove.',
            ritorno = { "Cerchi il mio fianco? Ci ho messo qualcuno ad aspettarti.", "Sei passato di lato, come i ladri. Oggi ho chiuso le porte." },
            meta = { "Gira pure intorno. Non c'è più un lato debole." } },
        forza = { come = 'con la Forza', ricordo = 'Una mano che non c\'era, stretta alla gola.',
            ritorno = { "Di notte sento ancora quella mano alla gola. Stanotte la taglio.", "La Forza era con te. Io, invece, ho avuto tempo di studiarla." },
            meta = { "Alza pure la mano. Stavolta non succede niente." } },
        fuoco = { come = 'a colpi di blaster', ricordo = 'Ho contato i colpi. Al settimo ho perso il conto.',
            ritorno = { "Mi hanno tolto sei colpi dal petto. Te li riporto.", "Tanti colpi per buttarmi giù. Nessuno per tenermici." },
            meta = { "Ancora blaster? Ho più buchi che paura." } },
        sconosciuto = { come = 'senza nemmeno voltarti', ricordo = 'Di quel giorno ricordo solo la fine.',
            ritorno = { "Non sai nemmeno come mi hai battuto, vero? Io sì. Ogni secondo.", "Per te era un giorno qualunque. Per me è stato l'ultimo, quasi." },
            meta = { "Adesso mi guardi. Finalmente mi guardi." } },
    },

    memoria = {
        operativo = {
            "Dov'è {operativo}? Non sono qui per te. Non ancora.",
            "{operativo}. Ho inciso quel nome sul calcio dell'arma, così non mi sbaglio.",
            "Di' a {operativo} di farsi avanti. Abbiamo un discorso a metà.",
        },
        caduto = {
            "Come sta {caduto}? L'ultima volta, a terra, non rispondeva più.",
            "Ho ancora addosso il sangue di {caduto}. Non l'ho lavato via.",
            "{caduto} ha fatto il tuo nome, prima di cadere. Ho pensato di portartelo.",
        },
        sfuggita = {
            "L'ultima volta hai lasciato le cose a metà. Io a metà non lascio niente.",
            "Ti ho visto scappare. Da allora dormo meglio.",
            "Stesso conto, ancora aperto. Chiudiamolo.",
        },
        tradimento = {
            "Ho mangiato alla tua tavola. Ho contato i coltelli.",
            "Mi hai dato un letto, un'arma e la tua schiena. L'ultima è stata un errore.",
            "Credevi di avermi perdonato. Non te l'avevo chiesto.",
        },
    },

    momenti = {
        ritorno = {
            titolo = '{nome} · {grado}',
            testi = {
                "Mi riconosci? Guarda meglio: {cicatrice}. È opera tua.",
                "Mi hai battuto {come}. Poi hai fatto l'errore di andartene.",
                "{ricordo} Lo senti anche tu? No. Ma lo sentirai.",
                "Hai lasciato un corpo nella polvere. Il corpo ti ha seguito.",
                "Ho raccontato a tutti che mi hai battuto {come}. Oggi racconto il finale.",
            },
            scelte = {
                { id = 'riconosci', rispetto = 1,
                    testo = { 'Ti avevo visto cadere. Rispetto chi si rialza.', 'Mi ricordo di te. Intorno scappavano tutti, tu no.' },
                    risposta = { 'Allora combatti come se lo pensassi.', 'Belle parole. Le farò scrivere sulla tua tomba.', 'Non parlare così. Rischio di esitare.' } },
                { id = 'provoca', rancore = 1,
                    testo = { 'Ti ho già seppellito una volta. Ho tenuto la pala.', 'Chi sei? Ho perso il conto di voi.' },
                    risposta = { 'Ridi. Voglio ricordarti così.', 'Questa te la faccio ripetere in ginocchio.', 'Lo sapevi, il mio nome. Lo saprai meglio.' } },
                { id = 'taci', testo = '(Alza l\'arma, senza rispondere)',
                    risposta = { 'Giusto. Abbiamo già detto tutto.', 'Nemmeno una parola. Peggio per te: era l\'ultima occasione.' } },
            },
        },
        meta = {
            titolo = '{nome} sanguina',
            testi = {
                "Sì... eccoti. È questo che ricordavo.",
                "{ricordo} E sono ancora qui. Chiediti perché.",
                "Conosco questo dolore. Ce l'ho addosso da allora: {cicatrice}.",
                "L'altra volta hai vinto {come}. Stavolta cadiamo insieme.",
                "Tutto qui? Ho {cicatrice}, e tu mi fai il solletico?",
            },
            scelte = {
                { id = 'tregua', rispetto = 1,
                    testo = { 'Basta così. Non devi morire per chi ti ha mandato.', 'Posa l\'arma. Hai già dimostrato chi sei.' },
                    risposta = { 'Nessuno me l\'aveva mai chiesto. ...No. Combatti.', 'Chiedimelo di nuovo, quando sarò a terra.' } },
                { id = 'incalza', rancore = 1,
                    testo = { 'Sta cedendo. Finitelo.', 'Resta giù. Ormai sai come si fa.' },
                    risposta = { 'Vieni a finirmi TU.', 'Questa me la segno. Accanto alle altre.' } },
            },
        },
        resa = {
            titolo = '{nome} è a terra',
            testi = {
                "Prima {come}. Ora così. Non ho più niente da farti distruggere.",
                "{ricordo} Questa volta, almeno, ti vedo in faccia.",
                "Guarda: {cicatrice}. Ho imparato tutto da te. Tranne come vincere.",
                "Mi hai battuto {come}. Eppure mi rialzo. Chiedimi perché. Nemmeno io lo so più.",
                "Il motto lo ricordi, vero? «{motto}» ...Suonava meglio in piedi.",
            },
            scelte = {
                uccidi = { testo = 'Questa volta controllo che tu non respiri.', risposta = '{ultime}' },
                lascia = { testo = 'Vattene. Se torni, non parleremo.',
                    risposta = { 'Mi hai tolto anche il motivo per odiarti. Maledizione.', 'Sentirai il mio nome, un giorno. Non avrai da preoccuparti.' } },
                interroga = { testo = 'Chi verrà dopo di te? Parla.',
                    risposta = { 'Qualcuno che ha studiato i miei errori. Ti dico dove colpire.', 'C\'è già chi affila il tuo nome. Ascolta bene, lo dico una volta.' } },
                recluta = { testo = 'Nessuno mi conosce come te. Combatti al mio fianco.',
                    risposta = { 'Tre volte mi hai battuto. Voglio vedere la quarta dal tuo lato. Dammi tempo.', 'Non ti perdono. Ma ti seguo. Aspettami alla base.' } },
            },
        },
        indizio = {
            titolo = 'Qualcosa non torna',
            testi = {
                "{nome} ha pulito l'arma due volte, stanotte. Guardava la tua porta.",
                "Manca un comunicatore. {nome} ha risposto prima che qualcuno facesse la domanda.",
                "{nome} ha chiesto i turni di guardia. Solo i tuoi.",
                "Nel sonno, {nome} ripete sempre la stessa frase: «{motto}»",
                "{nome} non mangia più con gli altri. Si tocca il segno che hai lasciato: {cicatrice}.",
            },
            scelte = {
                { id = 'affronta', rancore = -1, testo = 'Porta da bere. Parlatene da soli.',
                    risposta = { '«Credevo che nessuno lo avesse notato.» Resta a lungo in silenzio. Poi beve.', 'Ti ascolta fino in fondo. Per la prima volta abbassa gli occhi.' } },
                { id = 'ignora', testo = 'Lascia correre.', risposta = { 'La luce nella sua stanza resta accesa fino all\'alba.', 'Nessuno dice altro. È questo che preoccupa.' } },
                { id = 'minaccia', rancore = 1, testo = '«Ti ho battuto tre volte. Posso arrivare a quattro.»',
                    risposta = { 'Sorride. È la prima volta che lo vedi sorridere.', 'Annuisce. Troppo in fretta.' } },
            },
        },
    },
}
