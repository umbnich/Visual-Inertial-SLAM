# Fattibilità: sistema Nemesi per STAR WARS Zero Company

Fase 0, stato al 1 gennaio 2027. **Fase non ancora chiusa**: mancano i dati del PC di gioco e i nomi delle funzioni di combattimento.

## Sintesi

- Una mod Lua che legge lo stato della missione, scrive file propri e mostra finestre è realizzabile: altre mod lo fanno già.
- Intercettare danni e sconfitte è possibile: un'altra mod ci riesce. **I nomi delle funzioni però non li ho trovati**, quindi qui non ne indico nessuno.
- I due punti più rischiosi sono far comparire la nemesi in missione e trasformarla in recluta.
- Nessun requisito è risultato impossibile. Uno non si può garantire al 100%: che il gioco non si chiuda mai per un errore.

Legenda fonti: [W1] guida, [W2] prima mod Lua, [W3] buone pratiche, [W4] animazioni, [W5] interfaccia, [R] README di ZCSDK Runtime, [U] documentazione UE4SS. Link in fondo.
"Confermato" significa documentato da queste fonti. **Niente è stato ancora provato sul tuo gioco.**

## 1. Ambiente

| Cosa | Valore | Stato |
|---|---|---|
| Motore | Unreal Engine 5.6.1 [W1] | confermato |
| Ultima build Steam documentata | 201250, aggiornamento del 10/11/2026 [R] | confermato; può esserci una build più recente |
| Patch nota | 1.2 (ottobre 2026), più correzione del 10/11 | confermato da ricerca web |
| UE4SS | pacchetto Nexus mod 9, v1.1.0-rc3, che nel log risulta `UE4SS - v3.0.1 Beta` [R] | confermato fino alla build 201250 |
| UE4SS standard | non si avvia correttamente su questo gioco [W1] | confermato: serve il pacchetto mod 9 |
| Eseguibile | `SWZeroCompany\Binaries\Win64\SWZeroCompany.exe` [R] | confermato |
| Cartella mod Lua | `...\Win64\ue4ss\Mods\<Mod>\Scripts\main.lua` più `enabled.txt` [W2][R] | confermato |
| Log | `...\Win64\ue4ss\UE4SS.log` [R] | confermato |
| Versioni installate sul tuo PC | | **da raccogliere** |

Dopo ogni aggiornamento del gioco le firme di UE4SS possono non valere più, e allora nessuna mod Lua parte [R].
L'aggiornamento del 10/11 ha rotto due firme (`ConsoleManager` e `GUObjectHashTables`), che [R] fornisce rigenerate. Se usi solo la mod 9, il tuo log dirà se bastano le sue.

## 2. Agganci richiesti

| Aggancio | Stato | Cosa so | Cosa manca |
|---|---|---|---|
| Stato e fine missione | **confermato** (lettura) | Classe `BRGameMissionActor`, campi `bIsMissionActorReady`, `bIsMissionEnding`, `MissionStatus` (0 inattiva, 1 attiva, 2 riuscita, 3 fallita) [W2] | La classe espone eventi di inizio e fine, ma la fonte non ne dà il nome. Alternativa: lettura periodica dei campi |
| Morte del nemico | **incerto, probabile** | Il prototipo Tactical Info+ ha registrato 10 danni, 1 sconfitta e 3 colpi mancati in una partita [W5] | Nome della funzione o dell'evento |
| Autore del colpo | **incerto** | Nessuna fonte lo documenta | Quale parametro porta l'autore |
| Tipo di attacco | **incerto** | Le abilità sono oggetti distinti (es. `GA_Typical_SingleTarget_C`) [W4], quindi il tipo potrebbe ricavarsi da abilità o arma | Collegamento tra colpo mortale e abilità; come riconoscere esplosivo, cecchino, corpo a corpo, Forza |
| Fiancheggiamento | **incerto** | Niente | Se il gioco lo espone al momento del colpo |
| Comparsa dei nemici | **incerto, probabile** | `NotifyOnNewObject` avvisa quando nasce un oggetto di una classe [U]. L'avviso arriva prima che l'oggetto sia pronto [W4] | Classe dei nemici e momento sicuro per modificarli |
| Rango, boss, personaggi di trama | **incerto** | Niente | Campo o etichetta che li distingue |
| Reclutamento | **incerto** | ZCSDK modifica da Lua le reclute già generate (classe, talento) [R]. Uno strumento della comunità rende reclutabili i droidi da battaglia [W1] | Come creare una recluta a partire da un nemico preciso |

## 3. Funzioni della mod

| Requisito | Stato | Nota |
|---|---|---|
| `core/` in Lua puro con test | **confermato** | Non dipende dal gioco |
| File di salvataggio della mod | **confermato** | Altre mod scrivono file propri [W3][W5] |
| Separazione per campagna | **incerto** | Serve un identificativo stabile della campagna |
| Comandi di debug | **confermato** via tasti (`RegisterKeyBind` [W2]) | `RegisterConsoleCommandHandler` esiste [U], ma la console del gioco è da verificare |
| Ritorno della nemesi | **incerto** | Strada preferita: trasformare un nemico già presente. Creare un'unità nuova è più rischioso |
| Nome e cicatrice | nome **incerto**, cicatrice **incerta** | La cicatrice visibile dipende dai modelli. Ripiego: descriverla nel testo |
| Corazza, resistenza, contrattacco, congegno | **incerto** | Da collegare a statistiche o abilità esistenti |
| Fumogeni e uso della copertura | **incerto, rischio alto** | Richiede di influenzare le decisioni dell'IA |
| Guardie e squadra | **incerto, rischio alto** | Richiede nuove unità, oppure di riusare nemici vicini |
| Soglia del 50% di vita | **incerto** | Serve il campo della vita |
| Finestre con 2-4 scelte | **confermato in parte** | `WBP_GenericPopupMessage_Small_C` con pulsanti è usata da Character Share nella Databank [W5]. In missione non è documentata |
| Finestra nera senza blu | **incerto** | Da provare sui colori della finestra nativa. Ripiego: finestra creata dalla mod |
| Resa al posto della morte | **incerto, rischio alto** | Bisogna fermare la morte prima che sia definitiva. Ripiego: dialogo a fine missione |
| Arma unica | **incerto** | ZCSDK assegna oggetti una volta per salvataggio [R]; un'arma nuova può richiedere un pacchetto di asset |
| Tradimento | **incerto, rischio alto** | Cambiare fazione in missione non è documentato |

## 4. Limiti certi

1. `RegisterHook` non funziona sulle funzioni delegate, e la funzione deve essere già caricata [U]. Se la morte passa solo da un delegate o da C++ non esposto, servirà leggere lo stato delle unità.
2. Sulle funzioni Blueprint (`/Game/`) il callback arriva **dopo** l'esecuzione [U]: con quelle non si può prevenire una morte.
3. `pcall` intercetta gli errori Lua, **non** i crash nativi [W3]. "La mod si disattiva se un aggancio fallisce" è realizzabile; "il gioco non si chiude mai" non è garantibile.
4. Il gioco può riusare o distruggere gli oggetti: ogni riferimento va ricontrollato subito prima dell'uso [W3].

## 5. Impossibile

Nulla di dimostrato finora. Dopo i dati, qui finirà ciò che il dump esclude.

## 6. Fonti non consultate

- Pagine Nexus 9 e 226: rispondono con una verifica anti-bot, che non ho aggirato.
- Repository dell'SDK (`Dekita/SWZeroCompanySDK`, indicato anche dalla guida): accesso non autorizzato in questa sessione.

Il dump fatto sul tuo PC può sostituire l'SDK, e corrisponde esattamente alla tua build.

## 7. Per chiudere la fase 0

1. Installa la mod Nexus 9, se non c'è già. È una modifica alla cartella del gioco: prima copia `Binaries\Win64` altrove.
2. Avvia il gioco, carica una **missione tattica con nemici visibili** e premi **Ctrl+J**. Il gioco si blocca per un po': aspetta. Crea `UE4SS_ObjectDump.txt`.
3. Chiudi il gioco. Salva `strumenti/raccogli_dati.ps1` **fuori** dalla cartella del gioco, per esempio sul Desktop.
4. Apri PowerShell in quella cartella e lancia, con il tuo percorso:
   ```
   powershell -ExecutionPolicy Bypass -File .\raccogli_dati.ps1 -Gioco "C:\Program Files (x86)\Steam\steamapps\common\Star Wars Zero Company"
   ```
5. Mandami `dati_nemesi.zip`. Contiene versioni, elenco delle mod, log di UE4SS e righe utili del dump. Il nome utente di Windows nei percorsi viene tolto.

Lo script legge soltanto: non scrive nella cartella del gioco. È stato provato con PowerShell 7.4 su una cartella finta, non ancora su Windows.

## Fonti

- [W1] https://modding.wiki/en/StarWarsZeroCompany/Developers
- [W2] https://modding.wiki/en/StarWarsZeroCompany/Developers/UE4SS_First_Lua_Mod
- [W3] https://modding.wiki/en/StarWarsZeroCompany/Developers/UE4SS_Lua_Best_Practices
- [W4] https://modding.wiki/en/StarWarsZeroCompany/Developers/UE4SS_Animation_Cameras_Presentation
- [W5] https://modding.wiki/en/StarWarsZeroCompany/Developers/UE4SS_UI_Modding
- [R] https://github.com/EnvianMods/ZCSDK-Runtime-Release
- [U] https://github.com/UE4SS-RE/RE-UE4SS/tree/main/docs
