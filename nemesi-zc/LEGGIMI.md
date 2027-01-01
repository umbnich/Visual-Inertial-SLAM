# Nemesi ZC

Mod Lua per STAR WARS Zero Company. **Mai provata nel gioco vero**: i test usano un gioco finto.

## Prima di installare

1. Copia altrove la cartella `SWZeroCompany\Binaries\Win64`.
2. Fai un salvataggio manuale nuovo e usa quello per le prove.
3. Installa UE4SS per Zero Company (Nexus, mod 9).

## Installare

Copia la cartella `NemesiZC` in `SWZeroCompany\Binaries\Win64\ue4ss\Mods\`. Deve esistere `...\Mods\NemesiZC\Scripts\main.lua`.
Per toglierla, cancella la cartella `NemesiZC`.

## Prove, una alla volta

Il livello si cambia in `NemesiZC\Scripts\data\config.lua`, riga `fase = 2`. Riavvia il gioco dopo ogni modifica. Passa al livello dopo solo se quello prima va bene.

| fase | Cosa provare | Cosa deve succedere |
|---|---|---|
| 2 | Menu principale | In `nemesi.log` compare `Pronta` e nessun `Aggancio NON riuscito` |
| 2 | Ctrl+Maiusc+F7, poi F1 due volte | Compare il motto, poi il dialogo con le scelte, poi si chiude |
| 2 | Una missione: uccidi con blaster, granata, corpo a corpo, cecchino | Una riga `NEMICO SCONFITTO` per nemico, con autore e attacco giusti |
| 2 | **Dopo** aver salvato a parte, in missione: Ctrl+Maiusc+F9 | Un nemico cambia colori o segni. Nel registro c'è `Aspetto di` con quante parti sono cambiate |
| 2 | Nel tuo turno, in combattimento: Ctrl+Maiusc+F10 | Un operativo diventa ferito: zero azioni, metà movimento. F10 di nuovo lo guarisce |
| 2+ | Se F10 ha funzionato, `feriti = true` in `config.lua`, poi fai cadere e rianimare un operativo | Resta ferito fino a fine missione |
| 2 | In missione, Ctrl+J, poi aspetta | Il dump per trovare abilità ed effetti |
| 3 | In missione Ctrl+Maiusc+F5, poi entra in combattimento | `NEMESI IN CAMPO` e un nemico con il nome nuovo |
| 4 | Ctrl+Maiusc+F5, poi F6 due volte prima del combattimento | Grado Nemesi, tre contromisure, scorta |
| 3+ | Se F9 ha funzionato, `aspetto = true` in `config.lua` | La nemesi entra in campo con il suo aspetto |
| 5 | Come sopra, scendi sotto il 50% e poi uccidi | Motto, ritorno, metà vita, resa |
| 6 | **Solo su un salvataggio di prova**: recluta e gioca 1-2 missioni | La recluta entra nel roster |

Alla fase 6 la recluta resta nel salvataggio del gioco anche se togli la mod.

## Comandi

- Dialoghi: **F1-F4**.
- Ctrl+Maiusc+**F5** crea una nemesi, **F6** cambia grado, **F7** apre un dialogo, **F8** scrive lo stato nel registro, **F9** prova l'aspetto su un nemico in campo, **F10** rende ferito un operativo.
- Il motto sparisce da solo; F1 lo salta.
- Console, se disponibile: `nemesi crea|grado 3|dialogo resa|stato|aspetto|ferito`.

## Cosa mandarmi

Salva `strumenti/raccogli_dati.ps1` sul Desktop, apri PowerShell lì e lancia, con il tuo percorso:

```
powershell -ExecutionPolicy Bypass -File .\raccogli_dati.ps1 -Gioco "C:\Program Files (x86)\Steam\steamapps\common\Star Wars Zero Company"
```

Poi mandami `dati_nemesi.zip`. Se il gioco si chiude da solo, mandami lo stesso lo zip e dimmi cosa stavi facendo.

## Limiti noti

- Se ricarichi a metà missione, la mod dimentica chi era ferito.
- Se carichi un salvataggio fatto **a metà** missione, le uccisioni precedenti non contano.
- La mod si spegne dopo 5 errori, ma Lua non può fermare un crash interno del gioco.

## Test, dalla cartella `nemesi-zc`

```
lua test/test_core.lua
lua test/simulazione.lua 42 20
lua test/test_adapter.lua     (solo Linux o macOS)
```
