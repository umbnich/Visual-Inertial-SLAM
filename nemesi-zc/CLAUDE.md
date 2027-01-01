# Nemesi ZC

Mod Lua (UE4SS) per STAR WARS Zero Company, PC, Unreal Engine 5.6.1. Rispondi all'utente **in italiano**.

**Stato: versione 0.3.0, mai provata nel gioco vero.** I test usano un gioco finto: dimostrano che la logica regge, non che gli agganci funzionino. Non dire che qualcosa funziona finché non lo mostra `nemesi.log`.

## Regole dell'utente

- Non inventare nomi di classi, funzioni o eventi: cercali nell'SDK o nel dump di UE4SS. Se non li trovi, dillo.
- Prima di modificare file del gioco: backup e conferma. Non toccare mai i salvataggi del gioco.
- Se un aggancio fallisce, la mod si disattiva e lo scrive nel registro.
- I test in gioco li fa l'utente: dagli i passi esatti e il registro da mandare.
- Testi originali in italiano, niente battute copiate da altri giochi. Finestre nei toni del nero, senza blu.
- Il reclutamento non è istantaneo: servono più incontri.
- Niente cambio di statura della nemesi: provato sulla carta e scartato dall'utente.

## Struttura

Se hai ricevuto il pacchetto, estrai `NemesiZC.zip` dentro una cartella `mod/`: i test cercano `mod/NemesiZC/`.

| Dove | Cosa |
|---|---|
| `mod/NemesiZC/Scripts/main.lua` | Avvio, agganci, tasti, protezione dagli errori |
| `.../core/` | Regole in Lua puro. Nessuna chiamata al gioco |
| `.../adapter_zc/` | Unico punto che parla con il gioco (`gioco.lua` per le letture, `partita.lua` per la missione) |
| `.../data/` | Numeri, testi, parole chiave e `config.lua` |
| `mod/NemesiZC/salvataggi/` | Un file JSON per campagna |
| `strumenti/raccogli_dati.ps1` | Raccoglie registri e dump in `dati_nemesi.zip`, senza scrivere nel gioco |
| `LEGGIMI.md` | Installazione e prove, in ordine |
| `FATTIBILITA.md` | Agganci trovati, incerti e limiti, con le fonti |

## Comandi

Dalla cartella che contiene `mod/` e `test/`, con Lua 5.4:

```
lua test/test_core.lua
lua test/test_adapter.lua        (solo Linux o macOS)
lua test/simulazione.lua 42 20   (seme, missioni)
```

Dopo ogni modifica devono passare i primi due. Se aggiungi un comportamento, aggiungi la prova.

## Interruttori in `data/config.lua`

- `fase`: 2 registro, 3 ritorno, 4 contromisure e gradi, 5 dialoghi, 6 reclutamento e tradimento. Alzala di uno solo alla volta. La fase 6 cambia il roster della campagna: solo su un salvataggio di prova.
- `aspetto`: colori e segni. Prima deve riuscire Ctrl+Maiusc+F9.
- `feriti`: ferito che cammina. Prima deve riuscire Ctrl+Maiusc+F10.
- `sonda_fiancheggiamento`: incerta, per ora spenta.

## Trappole già trovate

- `pcall` ferma gli errori Lua, non i crash interni del gioco: controlla `IsValid` subito prima di usare un oggetto.
- `RegisterHook` non aggancia i delegate. Su `/Script/` scatta prima della funzione, su `/Game/` dopo.
- `GetFullName` sul frammento del nome restituisce il percorso dell'oggetto: usa `FirstName` e `LastName`.
- La stessa morte arriva da due agganci: `partita.lua` scarta i doppioni.
- Lo stato cambia solo a fine missione; `core/cronologia.lua` lo riavvolge se si ricarica un salvataggio.
- Per i feriti si riduce solo il valore corrente di `MovementPerAP`, mai quello di base, perché non resti dopo la missione.
- Serve UE4SS specifico per il gioco (Nexus, mod 9). Dopo una patch può smettere di funzionare.
- L'SDK usato è di settembre 2026, più vecchio dell'ultima build nota (201250).

## Prossimi passi

1. Leggere `dati_nemesi.zip` dopo la prima prova: prima `nemesi.log`, poi `UE4SS.log`, `riepilogo.txt` e `dump_filtrato.txt`.
2. Correggere `data/attacchi.lua`, `data/ranghi.lua` e `data/aspetto.lua`: le parole chiave sono ipotesi.
3. Riempire `data/effetti_gioco.lua` con percorsi reali. Finché è vuoto, fumogeni, contrattacco e congegno danno solo vita, e l'arma unica non viene consegnata.
4. Idee proposte, non ancora scritte: operativo abbandonato che torna come prigioniero o nuova nemesi; **lutto** basato sui legami del gioco (`BrunoBondsCentral`, `BrunoRosterManager.NewlyDeadCharacters`), con intensità da scegliere con l'utente; voci alla base, eredità, vendetta, agguato.
