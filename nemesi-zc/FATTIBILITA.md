# Fattibilità: sistema Nemesi per STAR WARS Zero Company

Fase 0, stato al 1 gennaio 2027. **Da chiudere con la prova in gioco**: mancano i dati del tuo PC.

## Sintesi

- Una mod Lua che legge lo stato della missione, scrive file propri e mostra finestre è realizzabile: altre mod lo fanno già.
- I nomi per morte, autore, attacco, missione, campagna e reclutamento esistono nell'SDK. Vanno provati sulla tua build, più recente dell'SDK.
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

Nomi presi dall'SDK di Dekita [S], ricavato dal gioco di settembre 2026. "Trovato" vuol dire che il nome esiste lì, **non** che l'ho visto funzionare.

| Aggancio | Stato | Nome |
|---|---|---|
| Morte del nemico | **trovato**, da provare | `BRGameMissionActor:HandleOnUnitKilled`, riserva `TeamTurnTelemetryAggregator:OnUnitKilled` |
| Autore del colpo | **trovato**, da provare | `FUnitKilledEventData.Instigator` |
| Tipo di attacco | **trovato in parte** | `FUnitKilledEventData.InstigatorAbility`, con `AbilityID`, `AbilityType`, `WeaponTypeTags`, `DeathTypeOverrideTags`. I valori dei tag non sono nell'SDK: li leggeremo nel registro |
| Danni ricevuti | **trovato**, da provare | `TeamTurnTelemetryAggregator:OnUnitDamaged` |
| Fiancheggiamento | **trovato**, incerto | `BitReactorGameStatics:IsCoverFlankedByShooter`; non so se dopo la morte risponde bene |
| Inizio e fine missione | **trovato** | `BRGameMissionActor.MissionStatus`, `bIsMissionEnding`, `bIsCurrentlyInEncounter` |
| Comparsa dei nemici | **trovato** | `UnitEventDispatcher.OnUnitSpawned` è un delegate, non agganciabile da Lua. La mod cerca i `BitReactorGameCharacter` a inizio scontro |
| Campagna, turno, missione | **trovato**, da provare | `BrunoGameInstance.StrategyData` |
| Rango, boss, trama | **incerto** | Nessun campo "rango". La mod cerca parole in classe e tag (`data/ranghi.lua`), da correggere con il registro |
| Reclutamento | **trovato**, rischio alto | `BrunoRosterStatics:CreateAndRecruitCharacter` |
| Cambio di squadra | **trovato**, rischio alto | `TacticalGameState:PerformTeamSwitch` |

## 3. Cosa fa la mod e cosa manca

| Requisito | Come è fatto | Cosa manca |
|---|---|---|
| Regole, gradi, dialoghi, salvataggi | In `core/`, con test | |
| Ricarica di un salvataggio | La nemesi torna a quel momento, in base a turno e missione | |
| Ritorno della nemesi | Un nemico già presente prende nome e contromisure | Prova in gioco |
| Cicatrice | Nei testi, e come sporco, bruciature o usura se il materiale del nemico ha quei parametri | Da provare con Ctrl+Maiusc+F9. Una cicatrice precisa sul volto richiede un pezzo o un materiale del gioco, da cercare nel dump |
| Aspetto | Colore personale con `UCustomizationFragmentInstanceMaterialColor:SetColor` | Non so quali nemici abbiano colori modificabili: lo dice il registro |
| Ferito che cammina | Legge `BitReactorGameStatics_Unit:IsUnitDowned`; a ogni turno azzera `ActionPoints` e riduce `MovementPerAP` in `BitReactorCombatSet`. La rianimazione e l'abbandono sono quelli del gioco | Da provare che il gioco rilegga subito questi valori. I nemici non lo puntano di proposito |
| Memoria | Ricorda chi l'ha battuta, chi ha abbattuto, se lo scontro è rimasto aperto | |
| Corazza | Vita e `FlatDamageReduction` | La resistenza **solo** alle esplosioni richiede un effetto del gioco |
| Fumogeni, contrattacco, congegno | Per ora solo vita extra | Percorsi di abilità ed effetti, dal tuo dump, in `data/effetti_gioco.lua` |
| Guardie e squadra | I nemici più vicini, rinforzati e rinominati | Non restano per forza ai lati |
| Resa | La finestra si apre subito dopo la caduta: la scelta decide l'esito | |
| Arma unica | Nome e consegna pronti | Il percorso di un'arma esistente, dal dump |
| Abilità della recluta | Quelle che aveva da nemica, più le contromisure, ridate a ogni missione | Le abilità pensate per l'IA potrebbero non essere usabili dal giocatore |
| Aspetto della recluta | Quello di un membro del roster, con il nome della nemesi | Serve una classe adatta in `classe_recluta` |

## 4. Limiti certi

1. `RegisterHook` non funziona sulle funzioni delegate, e la funzione deve essere già caricata [U]. Se la morte passa solo da un delegate o da C++ non esposto, servirà leggere lo stato delle unità.
2. Sulle funzioni Blueprint (`/Game/`) il callback arriva **dopo** l'esecuzione [U]: con quelle non si può prevenire una morte.
3. `pcall` intercetta gli errori Lua, **non** i crash nativi [W3]. "La mod si disattiva se un aggancio fallisce" è realizzabile; "il gioco non si chiude mai" non è garantibile.
4. Il gioco può riusare o distruggere gli oggetti: ogni riferimento va ricontrollato subito prima dell'uso [W3].

## 5. Impossibile

Nulla di dimostrato finora. Dopo i dati, qui finirà ciò che il dump esclude.

## 6. Fonti non consultate

- Pagine Nexus 9 e 226: rispondono con una verifica anti-bot, che non ho aggirato.

## 7. Come provare

Vedi [LEGGIMI.md](LEGGIMI.md).

## Fonti

- [W1] https://modding.wiki/en/StarWarsZeroCompany/Developers
- [W2] https://modding.wiki/en/StarWarsZeroCompany/Developers/UE4SS_First_Lua_Mod
- [W3] https://modding.wiki/en/StarWarsZeroCompany/Developers/UE4SS_Lua_Best_Practices
- [W4] https://modding.wiki/en/StarWarsZeroCompany/Developers/UE4SS_Animation_Cameras_Presentation
- [W5] https://modding.wiki/en/StarWarsZeroCompany/Developers/UE4SS_UI_Modding
- [R] https://github.com/EnvianMods/ZCSDK-Runtime-Release
- [U] https://github.com/UE4SS-RE/RE-UE4SS/tree/main/docs
- [S] https://github.com/Dekita/SWZeroCompanySDK (commit 84d3a0a)
