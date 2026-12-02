# Resoconto dei run (`Final`)

Dal 12/01/2027 il resoconto sta in `docs/RESOCONTO.md` su GitHub (copia identica nella cartella locale `docs`). `Final/Output_folder` contiene solo gli output del run più recente (**12/01/2027**, nuovo riferimento). I run precedenti non sono conservati: di ognuno restano qui sotto le informazioni rilevanti, dal più nuovo al più vecchio. I dettagli completi sono nella Teoria metodologica (`docs/TeoriaMetodologica_moduli_idraulico_morfodinamico.md`, sezioni indicate per ogni run); lo stato del codice di ogni giorno è nella cronologia di GitHub.

Statistiche di validazione: intervalli al 95% dal bootstrap delle stazioni; test del segno con pareggi entro 1 mm (MM più vicino / HM più vicino / pari).

---

## Prossimi passi (aggiornati al 12/01/2027)

1. **Punti del run del 12/01/2027: chiusi** (sezione qui sotto, "Decisioni dopo il run"). Confronto su tutte le misure dirette (GNSS + ADCP), senza gruppo solo GNSS; altri tratti multi-thread spiegati con la regola di scelta ai nodi 104 e 582 (domanda 4, ora la prima tra le aperte).
2. **Domande per Carlo** (`docs/Domande_per_Carlo.md`): aperte la 4 (regola di scelta, riscritta il 12/01/2027 con i dati del run, la prima), la 2 (fonte di 1.62), la 3 e la 7; con risposta la 9 e la 5 (Carlo), la 1, la 6 e la 8 (Elisa, 30/11).
3. **Analisi di sensitività** (piano deciso il 30/11, domanda 8): un parametro alla volta attorno al run del 12/01/2027, circa 15 run. Parametri: n di Manning, `dx`, `glitch_tol`, α, larghezza al nodo, `L_node`, `S_floor_prctile`, regola di scelta della soluzione, compreso un run con l'altra soluzione asimmetrica ai nodi 104 e 582 (deciso il 12/01/2027; `force_other_solution = [104 582]` nel config, opzione aggiunta il 12/01/2027, default `[]`). Fissi: θ_BF/θ_c = 1.62, θ*_c = 0.03, coefficiente di Ikeda (letteratura) e portata del volo (misurata). Metriche: RMSE ed errore medio di raw, baseline, HM e MM su tutte le stazioni e sul gruppo `multi-thread (all types)`, MM − HM, ψ e numero di nodi asimmetrici, P95 della mappa MM − HM. **Script pronto il 12/01/2027:** `Final/SensitivityAnalysis.m` (15 varianti, poi il riferimento rifatto; risultati in `Output_folder/05_Sensitivity`), da far girare con Claude Code; riportare qui i risultati in una nuova sezione.
4. **Errore medio positivo:** su tutte le stazioni +0.25 m (HM), +0.31 m nella baseline. Il residuo fuori dalle pozze (+0.14 m, analisi del 20/11) va guardato con la sensitività (scabrezza, larghezze).
5. **Confronto 2019–2025:** se entra nel paper (domanda 7); documentare la correzione 2019 (checklist nella Scaletta).
6. **Scabrezza:** giustificare n = 0.03 (la baseline usa lo stesso n).
7. **Paper:** come presentare il contributo del modulo morfodinamico (coerenza fisica della ripartizione ai nodi, non accuratezza: nel multi-thread MM non è più vicino di HM).

---

## Run del 12/01/2027 — nuovo riferimento

Teoria metodologica §9.16 (baseline: §9.15).

**Cosa cambiava** (deciso il 30/11). ADCP diradati a 1.5 m (`adcp_min_spacing` = 1.5 nel config); nuovo gruppo "multi-thread (all types)" in `compare_modules_gnss` e `baseline_uniform_depth`; baseline senza rete (sezione 6 di `ModuleComparison`, primo run di questa funzione).

**Esito.** Primo tentativo: `Preprocessing_HydraulicModule.m` e `MorphodynamicModule.m` senza errori, `ModuleComparison.m` fermato con un errore alla sezione 6 (sotto). Corretta la sezione 6 di `ModuleComparison.m` e il commento di `wetarea_file` nel config, poi rilanciato solo `ModuleComparison.m` (HM e MM non dipendono dalla modifica): nessun errore, nessun warning. Il log stampa "Wet-area mask on the raw DTM grid: 1992156 wet pixels, all inside the DTM." La correzione è su GitHub dal 12/01/2027 (commit a72bec3): `Final` locale e GitHub sono di nuovo identici.

**Errore del primo tentativo.**

```
Error using assert
The wet-area mask must be on the grid of the raw DTM.
Error in ModuleComparison (line 89)
```

**Causa.** La riga 89 di `ModuleComparison.m` richiedeva che la maschera dell'area bagnata e il DTM grezzo avessero la stessa dimensione. I due file non l'hanno mai avuta:

| File | Righe × colonne | Riferimento in MATLAB | Primo nodo / centro della prima cella (X, Y) |
| --- | --- | --- | --- |
| `DTM/cutDTM_50cm_ORCO_UTM32N_ETRF2000.tif` | 14983 × 11818 | postings, passo 0.5 m | 406104.75, 5011211.25 |
| `WetArea_mask/I_wetarea_2025.tif` | 16232 × 13308 | celle, lato 0.5 m | 406123.25, 5011485.75 |

La maschera copre un rettangolo più grande del DTM (6654 × 8116 m contro 5908.5 × 7491 m), ma i due reticoli sono allineati: lo scarto tra i punti della maschera e i nodi del DTM è un multiplo esatto di 0.5 m. Controllo fatto in sola lettura: tutti i 1 992 156 pixel bagnati cadono su un nodo del DTM (scarto 0 m), nessuno fuori dal DTM e nessuno su un nodata. L'area bagnata è quindi la stessa sulle due griglie: 498 039 m².

**Perché viene fuori solo ora.** La baseline è la prima funzione che usa la maschera bagnata insieme al DTM grezzo dando per scontato che abbiano la stessa griglia. Il pre-processing e il modulo morfodinamico (righe 977–1031 di `Preprocessing_HydraulicModule.m` e la parte corrispondente di `MorphodynamicModule.m`) non lo assumono: portano ogni pixel bagnato sul DTM con le coordinate (`intrinsicToWorld` → `worldToIntrinsic`). Il loro log stampa infatti `isequal(R_dtm, Rmask_wetarea)` = 0 a ogni run, senza conseguenze. Il commento del config su `wetarea_file` ("same grid as the DTM") non era corretto: il pixel è lo stesso, l'estensione no.

**Correzione** (12/01/2027, approvata). Nella sezione 6 di `ModuleComparison.m` l'`assert` sulla dimensione è sostituito dallo stesso passaggio sulle coordinate del pre-processing: i pixel bagnati sono portati sulla griglia del DTM grezzo, con tre controlli (stesso passo di 0.5 m, nessun pixel fuori dal DTM, nessuno scarto dai nodi). A `baseline_uniform_depth` si passa la maschera sulla griglia del DTM; il riferimento della maschera serve solo per l'area della cella, perché quello del DTM è di tipo postings e non ha `CellExtentInWorldX`. Nel config il commento di `wetarea_file` ora dice: stesso pixel del DTM, estensione maggiore. La riesportazione della maschera è stata scartata: gli altri moduli leggono già bene quella attuale.

**Diradamento degli ADCP.** Il log riporta "ADCP: 8 transects, 1024 points (128 kept, minimum spacing 1.50 m)", come atteso. I punti GNSS sono identici al run del 20/11 sera (1002 righe uguali nei file dei residui di HM e MM). Nel totale i punti ADCP passano dal 51% all'11%.

**Warning.** Quelli di HM e MM sono identici al 20/11 sera. In `ModuleComparison` non compare più il warning sulla barra degli assi nelle figure esportate; non ci sono warning nuovi.

**Nodi.** Identici al 20/11 sera (il codice dei due moduli non è cambiato): 10 nodi asimmetrici, il nodo di testa 13 bilanciato (ψ = 0.73), 364 e 815 senza portata; S_b 0.57–1.00 S₀; bilancio chiuso, 10.76 m³/s all'uscita.

**Validazione** (punti dentro l'area corretta, intervalli al 95% dal bootstrap delle stazioni):

| Insieme | 20/11 sera: RMSE HM / MM, errore medio | 12/01/2027: RMSE HM / MM, errore medio | Punti |
| --- | --- | --- | --- |
| 48 GNSS | 0.30 / 0.30, +0.22 | invariato (punti GNSS identici) | 956 |
| 59 stazioni (con ADCP) | 0.40 / 0.40, +0.34 | 0.33 [0.27–0.39] / 0.34 [0.28–0.39], +0.25 [+0.20, +0.31] | 1957 → 1083 |
| Grezzo, 59 stazioni | 0.73, +0.68 | 0.65 [0.58–0.72], +0.60 | |

Il diradamento non cambia il modello: abbassa il peso dei transetti ADCP, che hanno residui più alti delle GNSS (sono nelle parti profonde; errore medio HM dei transetti +0.30 / +0.74 m). Con tutte le 59 stazioni l'RMSE scende di 7 cm e l'errore medio di 9 cm, e i numeri si avvicinano a quelli delle sole GNSS. Riduzione rispetto al grezzo: +0.314 m [+0.289, +0.341] in HM, +0.310 m [+0.285, +0.337] in MM. Test del segno MM / HM / pari invariato: 6 / 10 / 43, p = 0.45; MM − HM +0.4 cm [−0.0, +1.0]. Mappa MM − HM invariata (intervallo da −0.189 a +0.116 m, |dZ| ≤ 5 mm nel 69.5% dei pixel, P95 0.066 m).

**Classi delle stazioni.** 59 stazioni: canale singolo 45 (38 GNSS e 7 ADCP), a valle di una biforcazione 7 (s003-t09/t11/t12, s016, s032, s046, a05), a valle di una confluenza 1 (s048), altri multi-thread 6 (s007-t06/t07, s008, s044, s045, s047). Il gruppo a canali multipli ha quindi **10 stazioni GNSS e 14 in tutto** con ADCP e sottostazioni, non 11 e 15 come scritto il 30/11: dal 20/11 s015-t30 è sul tratto 30, nel canale singolo (§9.13).

**Gruppo "multi-thread (all types)"** (14 stazioni, 183 punti: 7 sotto una biforcazione, 1 sotto una confluenza, 6 altri multi-thread):

| Modulo | RMSE [m] | Errore medio [m] | Riduzione vs grezzo [m] |
| --- | --- | --- | --- |
| Grezzo | 0.61 [0.41–0.79] | +0.53 | — |
| HM | 0.33 [0.18–0.46] | +0.22 | +0.274 [+0.205, +0.344] |
| MM | 0.36 [0.19–0.50] | +0.22 | +0.251 [+0.181, +0.309] |

MM − HM: +0.023 m [−0.001, +0.041]; test del segno MM / HM / pari 5 / 9 / 0, p = 0.42. Il modulo morfodinamico non fa meglio nel multi-thread. L'intervallo tocca appena lo zero e la differenza viene quasi tutta dagli "altri multi-thread" (+0.042 m [+0.009, +0.057], 1 / 5). Sotto le biforcazioni MM − HM +0.002 m [−0.013, +0.031], 3 / 4.

**Baseline senza rete** (`GNSS_baseline_parameters.csv`):

| h₀ [m] | W = A_wet / L [m] | L [m] | S | A_wet [m²] | Q [m³/s] | n | Tratti sull'asse |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0.282 | 45.8 | 10 869 | 3.37·10⁻³ | 498 039 | 10.76 | 0.03 | 26 |

I valori coincidono con la stima a mano del 27/11 (W ≈ 46 m, S ≈ 3.4·10⁻³, L ≈ 10.9 km, h₀ ≈ 0.28 m).

**Raw, baseline, HM, MM per gruppo** (`GNSS_baseline_groups.csv`; RMSE / errore medio in m; intervallo della baseline dal bootstrap delle stazioni; test del segno HM / baseline / pari):

| Gruppo | St. | Punti | Raw | Baseline | HM | MM | Baseline − HM | HM / baseline / pari |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Canale singolo | 45 | 900 | 0.65 / +0.61 | 0.41 [0.33–0.48] / +0.33 | 0.33 / +0.26 | 0.33 / +0.26 | +0.074 [+0.044, +0.103] | 40 / 5 / 0, p = 8·10⁻⁸ |
| Sotto una biforcazione | 7 | 89 | 0.53 / +0.50 | 0.28 [0.15–0.36] / +0.21 | 0.27 / +0.21 | 0.27 / +0.21 | +0.011 [−0.057, +0.050] | 5 / 2 / 0, p = 0.45 |
| Sotto una confluenza | 1 | 20 | 0.35 / +0.35 | 0.07 / +0.07 | 0.04 / +0.04 | 0.04 / +0.03 | +0.025 | 1 / 0 / 0 |
| Altri multi-thread | 6 | 74 | 0.74 / +0.63 | 0.52 [0.10–0.75] / +0.35 | 0.43 / +0.30 | 0.47 / +0.28 | +0.085 [−0.035, +0.175] | 3 / 3 / 0, p = 1 |
| Multi-thread (tutti) | 14 | 183 | 0.61 / +0.53 | 0.38 [0.18–0.56] / +0.25 | 0.33 / +0.22 | 0.36 / +0.22 | +0.050 [−0.025, +0.113] | 9 / 5 / 0, p = 0.42 |
| Tutte le stazioni | 59 | 1083 | 0.65 / +0.60 | 0.40 [0.33–0.47] / +0.31 | 0.33 / +0.25 | 0.34 / +0.25 | +0.070 [+0.042, +0.097] | 49 / 10 / 0, p = 3·10⁻⁷ |
| Tutte senza s006 | 58 | 1066 | 0.65 / +0.60 | 0.40 [0.33–0.48] / +0.32 | 0.33 / +0.26 | 0.34 / +0.26 | +0.071 [+0.044, +0.097] | 49 / 9 / 0, p = 9·10⁻⁸ |
| 48 GNSS (calcolato a mano) | 51 | 956 | 0.60 / +0.56 | 0.35 / +0.27 | 0.30 / +0.22 | — | ≈ +0.05 | — |

La baseline toglie già gran parte dell'errore del DTM grezzo (raw − baseline +0.245 m [+0.235, +0.255] su tutte le stazioni, circa il 78% della riduzione del modulo idraulico, +0.314 m). Il modulo idraulico fa meglio della baseline di 7 cm in RMSE su tutte le stazioni, in modo significativo, e il vantaggio viene dal canale singolo (40 stazioni su 45). Nei gruppi multi-thread il vantaggio di HM (+5 cm) non è significativo: l'intervallo comprende lo zero e il test del segno dà 9 / 5. Nel multi-thread MM (0.36) è a metà strada tra HM (0.33) e baseline (0.38). La riga dei 48 GNSS non è un gruppo dei file: è ricavata da `GNSS_baseline_stations.csv` (RMSE pesato sui punti delle 51 stazioni GNSS, sottostazioni comprese), senza intervalli; coincide con la stima a mano del 27/11 (≈ 0.36 m).

**Stazioni del canale singolo non pari tra i moduli** (verificato il 12/01/2027): s006 (+0.26 cm) e s015-t30 (−0.37 cm). Il DTM corretto interpola i punti di tutte le sezioni (`scatteredInterpolant`, metodo `natural`), quindi vicino a un nodo i pixel del canale singolo risentono delle sezioni dei rami, dove la portata dei due moduli è diversa: a s006 differiscono di 0.4–2.6 cm solo i 4 punti verso la confluenza 166, a s015-t30 (sul nodo 1068) i punti vicini ai tratti 31 e 32, fino a 1.3 cm. Nessun effetto sui risultati; codice invariato; si dichiara nei Methods (Teoria §9.16, punto 23 della §9.4).

**Decisioni dopo il run** (Elisa, 12/01/2027):
- **Confronto solo con le GNSS:** non si aggiunge un gruppo. Il confronto si fa su tutte le misure dirette, GNSS + ADCP (gruppo "all stations"). Limite dichiarato: la media di un transetto ADCP non è il fondo medio della sezione (copertura delle parti profonde); controllo nel paper: sulle sole 48 GNSS RMSE 0.30 m, errore medio +0.22 m, contro 0.33 m e +0.25 m su tutte.
- **Altri tratti multi-thread:** in ogni stazione sui rami i due moduli differiscono solo per la portata del ramo. Ai nodi 104 e 582 il modulo morfodinamico toglie portata ai rami dove il fondo del modulo idraulico è già troppo alto (s007-t06 +0.52 m, s045 +0.69 m) e la aggiunge dove è troppo basso (s007-t07, s044). In questi nodi le due soluzioni asimmetriche sono quasi equidistanti da ψ_hyd (104: 0.35 e 0.75 contro 0.54; 582: 0.48 e 0.86 contro 0.67): la regola di scelta decide di fatto a caso, e la soluzione non scelta andrebbe nella direzione delle misure. Indicazione debole (una o due stazioni per ramo, residui grandi probabilmente da pozze), ma è un limite del metodo. Dati nella domanda 4 (ora la prima tra le aperte); nella sensitività un run con l'altra soluzione ai nodi 104 e 582. Dettagli: Teoria §9.16.

---

## Run del 20/11/2026 (sera)

Teoria metodologica §9.14.

**Cosa cambiava.** Maschera e DTM del tratto 0 accorciati prima dell'ombra del ponte stradale (`I_000.tif` riesportata in int16 0/1); regola per i salti isolati più stretta (picco solo se è un estremo locale e si stacca da entrambe le vicine di più di max(0.20 m, 3σ)); biforcazione 0 → 1, 2 aggiunta a `forced_bifurcations` nel config, perché il tratto 0 accorciato finisce a 61.5 e 67.6 m dai tratti 2 e 1, oltre `distance_threshold` = 51 m.

**Esito.** Tre script senza errori. Due tentativi falliti prima del run completo: "No mask detected" con la maschera in float32 (risolto riesportandola) e `fsolve` fermo per la biforcazione 0 → 1, 2 non riconosciuta (risolto con la biforcazione forzata). Warning uguali al 20/11 mattina, con gli ID spostati.

**Numerazione.** Il tratto 0 ha 13 sezioni invece di 15: tutti gli ID a valle scendono di 2 (492 → 490, 728 → 726, 1239 → 1237, 1070 → 1068, 1369 → 1367; nodo 15 → 13).

**Risultati.**
- **Tratto 0:** ultime 5 sezioni 260.10, 260.06, 260.02, 260.02, 260.02 m (prima risaliva a 261.36 m); pendenza del tratto 2.0·10⁻⁴, quella della retta. Le ultime due sezioni hanno la stessa quota per costruzione (in ogni tratto la prima e l'ultima sezione copiano la vicina).
- **Salti isolati:** corrette solo 726 (+0.36 e +0.39 m dalle vicine) e 1237 (+0.55 e +0.51 m). La 490 resta al valore grezzo 249.15 m.
- **Nodo 13 (testa della rete):** la finestra a monte copre solo il tratto 0 accorciato, quasi piatto, e S₀ è alzata alla soglia minima 1.22·10⁻³. D₀ da 1.18 a 2.53 m, β da 31.6 a 10.9, una sola soluzione (bilanciata), ψ da 0.82 a 0.73; Q₁/Q₂ nel modulo morfodinamico 7.91 / 2.85 m³/s. Fondo MM dei tratti 1–2 cambiato di pochi centimetri; modulo idraulico invariato. Gli altri nodi identici.
- **Validazione** (identica al 20/11 mattina entro 1 mm; nessuna stazione nei tratti 0–3):

| Insieme | Modulo | RMSE [m] | Errore medio [m] | Riduzione RMSE vs grezzo [m] |
| --- | --- | --- | --- | --- |
| 48 GNSS (grezzo 0.60, +0.56) | HM | 0.30 [0.23–0.37] | +0.22 [+0.16, +0.28] | +0.300 [+0.278, +0.325] |
| | MM | 0.30 [0.24–0.37] | +0.22 | +0.296 [+0.272, +0.320] |
| 59 stazioni con ADCP (grezzo 0.73, +0.68) | HM | 0.40 [0.32–0.47] | +0.34 [+0.27, +0.41] | +0.335 [+0.302, +0.369] |
| | MM | 0.40 [0.32–0.47] | +0.34 | +0.333 [+0.300, +0.369] |

  Differenza MM − HM: +0.5 cm [−0.1, +1.2] sulle 48 GNSS, test del segno 5 / 7 / 36, p = 0.77; con tutte le 59 stazioni +0.2 cm, 6 / 10 / 43, p = 0.45. Mappa MM − HM: P95 0.066 m.

**Decisioni prese dopo.** Punti 8 e 19 della §9.4 chiusi. Punto 21 (S₀ al nodo di testa): si tiene la soglia minima e si dichiara il limite; nessun nuovo run. Requisiti degli input: maschere int16 0/1, niente ponti o strutture dentro le maschere.

---

## Run del 20/11/2026 (mattina)

Teoria metodologica §9.13.

**Cosa cambiava.** `segments_to_smooth` e filtro dei salti a 1 m sostituiti da una regola unica per i salti isolati (`glitch_tol` = 0.20 m, prima versione: estremo locale con |e| oltre la soglia); s015 assegnata a mano al tratto 30; portata del volo 10.76 m³/s (giornaliera ARPA del 17/03/2025, coerente con la scala 2025).

**Risultati.**
- La regola corregge 4 sezioni: 14 (+0.55), 492 (−0.38), 728 (+0.38), 1239 (+0.53); i gradini dei tratti 12, 32, 34, 37 restano.
- Validazione identica al 19/11: 48 GNSS RMSE 0.30 m, errore medio +0.22 m; 59 stazioni 0.40 m, +0.34 m; test del segno 5 / 7 / 36, p = 0.77.
- Nodi invariati, salvo piccole variazioni a 244 e 1070. Alla sezione 256 (ramo del nodo 244) si trova una sola sponda, che viene specchiata: W₂ da 78.3 a 88.1 m senza cambiare la soluzione.
- Errore medio: correlazione 0.90 con la profondità osservata; viene soprattutto dalle pozze.

**Anomalie e decisioni prese dopo.**
- **492:** era il piede di un gradino di −0.71 m, portato a metà gradino → regola resa più stretta (verificata nel run della sera).
- **Fine del tratto 0:** risalita di 1.1–1.3 m nelle ultime sezioni → la maschera finiva sull'ombra di un ponte; accorciata.
- **s015-t30:** resta nella validazione, esclusa dal confronto tirante–profondità. s035 resta sul tratto 20.
- **Pozze:** confronto con e senza pozze (§9.11): 16 stazioni in pozza +0.34 m, 34 fuori +0.14 m (p = 0.008). Limite del metodo, dichiarato.

---

## Run del 19/11/2026

Teoria metodologica §9.10.

**Cosa cambiava.** Nodata −32767 dei DTM di segmento convertito in NaN alla lettura e media della sezione sui soli valori validi; dati ADCP (a01–a08) e sottostazioni (s003-t09/t11/t12, s007-t06/t07) nella validazione; `compare_modules_gnss.m` con i pareggi entro 1 mm.

**Risultati.**
- Salti segnalati dal filtro da 149 a 2; le sezioni alterne abbassate di 0.6–1.6 m sparite (170, 1160, 1176 entro 4 cm dal DTM completo). Residui: s006 da −1.47 a −0.21 m, s019 da −0.77 a +0.27 m, s020 da −0.45 a −0.04 m.
- 48 GNSS: RMSE da 0.36 a 0.30 m; errore medio da +0.12 a +0.22 m, diventato l'errore principale. MM − HM +0.4 cm [−0.2, +1.2], 5 / 7 / 36, p = 0.77.
- 59 stazioni: RMSE 0.40 m, +0.33 m. Gli ADCP coprono soprattutto le parti profonde, non guadabili: residuo 0.3–0.6 m più alto delle GNSS vicine; sono il 14% delle stazioni ma il 51% dei punti.
- Nodi: 1369 torna asimmetrico (β = 14.9); il nodo 15 salta da ψ = 0.41 a 0.82 solo perché ψ_hyd passa da 0.49 a 0.67.
- Nessuno dei due moduli riproduce il dislivello tra i rami di uno stesso transetto (s003, s007).

**Decisioni prese dopo.** Regola unica per i salti isolati al posto di `segments_to_smooth`; uso e peso degli ADCP chiesti a Carlo (domanda 6); anomalie minori di figure e log corrette nel codice.

---

## Run del 18/11/2026 (sera)

Teoria metodologica §9.8.

**Cosa cambiava.** Rete corretta: portata conservata ai nodi, rami 15, 16 e 29 senza portata (`no_flow_segments`), larghezze bankfull dal DTM (`node_width_source = 'dtm'`).

**Risultati.**
- Portata conservata a tutti i nodi: 10.80 m³/s all'uscita in entrambi i moduli (prima 9.99 → 7.83 in HM). Nodi 366 e 817 senza sistema; 127 559 pixel (6.4%) lasciati al DTM grezzo.
- 48 GNSS: RMSE 0.36 m, errore medio +0.12 m. Differenza MM − HM da +1.3 cm (significativa) a +0.4 cm [−0.1, +0.9] (non significativa). Test del segno corretto (pareggi entro 1 mm): 3 / 8 / 37, p = 0.23.
- 37 stazioni su 48 nel canale singolo: le classi fuori dal canale singolo (5, 1, 5 stazioni) sono troppo piccole.
- Trasporto solido al volo praticamente nullo (10⁻¹⁶–10⁻²¹ m³/s): al volo il modulo morfodinamico agisce solo tramite ψ.

**Anomalie e decisioni prese dopo.** Forti residui negativi (s006 −1.47, s019 −0.77, s020 −0.45 m) causati dal nodata dei DTM di segmento propagato dal filtro sui salti (verificato alla sezione 170) → corretto nel codice il 19/11. Il test del segno contava come vittorie le parità numeriche → corretto il 19/11. Classi delle stazioni chieste a Carlo (domanda 1).
