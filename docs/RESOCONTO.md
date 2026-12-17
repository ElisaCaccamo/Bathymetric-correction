# Resoconto dei run (`Final`)

Dal 01/12/2026 il resoconto sta in `docs/RESOCONTO.md` su GitHub (copia identica nella cartella locale `docs`). `Final/Output_folder` contiene solo gli output del run più recente (**01/12/2026**, nuovo riferimento). I run precedenti non sono conservati: di ognuno restano qui sotto le informazioni rilevanti, dal più nuovo al più vecchio. I dettagli completi sono nella Teoria metodologica (`docs/TeoriaMetodologica_moduli_idraulico_morfodinamico.md`, sezioni indicate per ogni run); lo stato del codice di ogni giorno è nella cronologia di GitHub.

Statistiche di validazione: intervalli al 95% dal bootstrap delle stazioni; test del segno con pareggi entro 1 mm (MM più vicino / HM più vicino / pari).

---

## Prossimi passi (aggiornati al 17/12/2026, dopo la scelta di n)

1. **Analisi di sensitività: fatta** (sezione del 03/12/2026: 15 run su 16 riusciti, `dx_20` fallito).
   - **`dx_20` con la nuova topologia: fatto** (sezione qui sotto, run del 15/12/2026).
     - A 10 m rete e risultati sono identici al run del 01/12/2026.
     - `dx_20` finisce senza errori, con una testata e la stessa rete.
     - `dx_5` è identico al run del 03/12/2026: l'RMSE di HM nel multi-thread resta 0.365 m, contro 0.332 m a 10 m.
   - **Scabrezza e coefficiente bankfull: cambiati nel config il 17/12/2026** (Teoria §9.20): n = 0.046 da Ferguson (2007), coefficiente bankfull 1.63 da Parker et al. (2007). Varianti di n nella sensitività: 0.030, 0.044, 0.049. **Da fare (Claude Code):** nuovo run di riferimento con i tre script, poi la sensitività completa (circa 2 ore e mezza); il run verifica anche le variabili rinominate.
2. **Domande per Carlo** (`docs/Domande_per_Carlo.md`): aperte la 4 (regola di scelta, la prima; con i risultati della sensitività e di `dx`), la 3 e la 7; con risposta la 11 (Carlo, 17/12/2026: si cambia n con una formula empirica; Ferguson 2007, n = 0.046, Teoria §9.20, nel config dal 17/12/2026), la 2 (fonte: Parker et al., 2007; 1.63 nel config dal 17/12/2026; il fattore (d84/d50)^0.9 ricordato da Carlo non è nel lavoro), la 10, la 9 e la 5 (Carlo). Il testo delle domande 5, 1, 6 e 8 è nella §9.19 della Teoria.
3. **Errore medio positivo:** su tutte le stazioni +0.25 m (HM), +0.31 m nella baseline. Con n da 0.025 a 0.040 scende da +0.29 a +0.19 m ma non si annulla; il residuo fuori dalle pozze (+0.14 m, analisi del 20/11) resta da spiegare.
4. **Notazione paper–codice: variabili rinominate il 15/12/2026** (Teoria §9.18): `D_HM_all`, `D_MM_all`, `eta_HM_all`, `eta_MM_all`, `D0_bf_all`, `D1_bf_all`, `D2_bf_all`, `W_axis`; cambiano anche i nomi dei file `.mat` di output dei due moduli e la colonna `W_axis_m` di `GNSS_baseline_parameters.csv`. **Da far girare (Claude Code):** `SensitivityAnalysis({'reference_rerun'})`, circa 11 minuti; risultati identici al run del 01/12/2026.
5. **Confronto 2019–2025:** se entra nel paper (domanda 7); documentare la correzione 2019 (checklist nella Scaletta).
6. **Paper:** contributo del modulo morfodinamico come coerenza fisica della ripartizione ai nodi, non accuratezza. La sensitività mostra che il segno di MM − HM nel multi-thread segue la soluzione scelta ai nodi 104 e 582, e che anche il numero di nodi asimmetrici dipende da α e dalla larghezza al nodo.

---

## Run di `dx` con la nuova topologia (15/12/2026)

Run eseguito il 15/12/2026 con `SensitivityAnalysis({'dx_5','dx_20','reference_rerun'})`: 34 min (14:17–14:51), nessun errore. Il codice è quello del pre-processing del 09/12/2026 (commit eeb06db e 1948d90):
- topologia dagli estremi dell'asse dei tratti (`segment_ends_cl`);
- biforcazioni e confluenze forzate saltate se già trovate in automatico;
- tolto il controllo automatico del verso dei tratti.

Codice e config non modificati. Prima del run ho salvato una copia di `Output_folder/05_Sensitivity`, con la riga `reference` del 01/12/2026 e i log del 03/12/2026, per i confronti qui sotto. Alla fine `current_override.m` non esiste. Le righe degli altri run nei due CSV sono rimaste invariate.

**Tempi.** `dx_5` 12.5 min, `dx_20` 10.0 min, `reference_rerun` 11.3 min.

**1. `reference_rerun` (dx = 10 m): identico al run del 01/12/2026.**
- **Metriche e nodi:** la riga `reference_rerun` di `sensitivity_summary.csv` coincide, campo per campo, con la riga `reference` di prima del run. Coincidono anche le righe di `sensitivity_nodes.csv` (ψ, ψ_hyd, tipo, S_b/S0, β, numero di soluzioni dei 12 nodi).
- **CSV della cartella del run:** i 9 file (gruppi, stazioni, baseline, mappa MM − HM, bilancio ai nodi e nei segmenti, classi delle stazioni) sono identici byte per byte a quelli del 03/12/2026.
- **Log:** identico a quello del 03/12/2026, a parte gli a capo dei messaggi, i numeri di riga del codice nei warning e i tempi.
- **Rete, uguale a prima:**
  - una sola testata (segmento 0, Q = 10.76 m³/s);
  - 12 biforcazioni (104, 203, 242, 364, 467, 582, 643, 815, 1068, 1291, 1367, 13);
  - 10 confluenze (68, 166, 269, 281, 497, 754, 783, 1119, 1318, 1447);
  - stessi segmenti a monte e a valle di ogni nodo, stesso warning sull'ordine topologico.
- **Verso dei tratti:** è dato da `segments_to_flip`, invariato; il bilancio delle portate nei segmenti è identico.
- **Warning "already found automatically":** nessuno, in nessuno dei tre run. Le tre biforcazioni forzate del config (35→34/36, 37→38/39, 0→1/2) non vengono trovate in automatico e restano forzate.

**2. `dx_20`: finito senza errori.**
- **Rete:**
  - una testata (nessun warning "Found N network heads"; il 03/12/2026 erano 4);
  - 12 biforcazioni e 10 confluenze, con gli stessi segmenti a monte e a valle del run a 10 m;
  - cambiano solo gli ID delle sezioni.
- **Corrispondenza dei nodi a 10 m → 20 m:**
  - biforcazioni: 104→54, 203→104, 242→124, 364→186, 467→238, 582→296, 643→327, 815→414, 1068→541, 1291→653, 1367→691, 13→7;
  - confluenze: 68→36, 166→86, 269→139, 281→145, 497→254, 754→383, 783→398, 1119→567, 1318→667, 1447→732.
- **ψ ai nodi** (riferimento → `dx_20`, nodi indicati con l'ID a 10 m; tra parentesi S_b/S0 a 20 m):

  | Nodo | 104 | 203 | 242 | 467 | 582 | 643 | 1068 | 1291 | 1367 | 13 |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Riferimento | 0.35 | 0.53 | 0.78 | 0.72 | 0.48 | 0.46 | 0.79 | 0.66 | 0.23 | 0.73 (bil.) |
  | `dx_20` | 0.71 (0.79) | 0.38 (0.85) | 0.89 (1.00) | 0.77 (0.99) | 0.88 (0.99) | 0.39 (0.78) | 0.89 (0.95) | 0.66 (0.97) | 0.17 (0.98) | 0.49 (bil., 1.00) |

  364 e 815 sono senza portata, come a 10 m. I nodi asimmetrici sono 9 e il bilanciato è 1, come nel riferimento.
- **Warning nuovi rispetto a `reference_rerun`** (oltre a "Sensitivity override active"):
  - "Section 60: non-positive area (-0.024), trying fallback with previous z_target", seguito da "no previous section in the same segment -> skip";
  - un secondo "invalid bankfull widths of the branches -> W1/W2 from the mask widths": compare ai nodi 54 e 238 (104 e 467 a 10 m); nel riferimento compare solo al 467.
  - Glitch corretti: 1 sezione (2 a 10 m).

**3. `dx_5`: identico al run del 03/12/2026.**
- Riga di `sensitivity_summary.csv`, righe di `sensitivity_nodes.csv` e i 9 CSV della cartella sono identici byte per byte a quelli del 03/12/2026, fatto con la vecchia topologia.
- **Rete:** una testata, 12 biforcazioni e 10 confluenze con gli stessi segmenti a monte e a valle del run a 10 m.
  - biforcazioni: 104→207, 203→402, 242→480, 364→722, 467→926, 582→1155, 643→1276, 815→1616, 1068→2120, 1291→2565, 1367→2717, 13→26;
  - confluenze: 68→134, 166→327, 269→533, 281→556, 497→984, 754→1494, 783→1552, 1119→2221, 1318→2618, 1447→2874.
- **ψ ai nodi**, con lo stesso ordine dei nodi a 10 m: 0.50, 0.57, 0.68, 0.65 (bilanciato), 0.80, 0.26, 0.80 (bilanciato), 0.69, 0.43, 0.51 (bilanciato). I nodi asimmetrici sono 7 e i bilanciati 3.
- **Warning nuovi rispetto a `reference_rerun`:** "Section 207: W_bf = 2.64 m < W_old = 19.00 m -> W_bf = W_old" (sezione madre del nodo 104 a 10 m), e un secondo "z_target clamped". Non compare più il warning "Exported image displays axes toolbar" del 03/12/2026.
- **RMSE di HM nel multi-thread:** la differenza resta. È 0.3651 m a 5 m contro 0.3319 a 10 m, gli stessi valori di prima: con la nuova topologia `dx_5` non cambia.

**Metriche** (stazioni nell'area corretta; MM − HM = differenza di RMSE, con l'intervallo al 95% dal bootstrap delle stazioni; P95 = 95° percentile di |MM − HM| sulla mappa):

| Run | `dx` [m] | Tutte: RMSE HM | RMSE MM | RMSE baseline | ME HM | Multi-thread (all types): RMSE HM | RMSE MM | MM − HM [IC 95%] | Altri multi-thread: MM − HM [IC 95%] | h0 [m] | Nodi asimmetrici / bilanciati | S_b/S0 min–max | P95 MM − HM [m] |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `reference_rerun` | 10 | 0.3316 | 0.3356 | 0.4014 | +0.251 | 0.3319 | 0.3552 | +0.0233 [−0.0011, +0.0413] | +0.0420 [+0.0093, +0.0574] | 0.282 | 9 / 1 | 0.57–1.00 | 0.066 |
| `dx_20` | 20 | 0.3388 | 0.3383 | 0.4028 | +0.258 | 0.3218 | 0.3195 | −0.0023 [−0.0097, +0.0117] | −0.0057 [−0.0155, +0.0219] | 0.280 | 9 / 1 | 0.78–1.00 | 0.040 |
| `dx_5` | 5 | 0.3410 | 0.3366 | 0.4013 | +0.253 | 0.3651 | 0.3403 | −0.0247 [−0.0488, +0.0029] | −0.0335 [−0.0648, +0.0477] | 0.282 | 7 / 3 | 0.80–1.00 | 0.091 |

Nel gruppo "altri multi-thread" l'RMSE HM / MM è 0.4312 / 0.4733 a 10 m, 0.4442 / 0.4386 a 20 m e 0.4851 / 0.4516 a 5 m. In tutti e tre i run le stazioni sono 59, di cui 14 nel multi-thread, e l'RMSE del DTM grezzo è 0.6460.

**Output_folder.** Contiene di nuovo il riferimento: `reference_rerun` è stato l'ultimo run e la riga è identica a quella del 01/12/2026.

---

## Analisi di sensitività (03/12/2026)

Script `Final/SensitivityAnalysis.m`: un parametro alla volta attorno al run di riferimento del 01/12/2026 (piano del 30/11, domanda 8). Il config non è stato modificato: ogni variante scrive il proprio parametro in `Output_folder/05_Sensitivity/current_override.m`, insieme a `save_figures = false` e `run_diagnostics = false`. Risultati in `Output_folder/05_Sensitivity`: `sensitivity_summary.csv`, `sensitivity_nodes.csv` e una cartella per run con il log e i CSV di `ModuleComparison`. Una sola modifica al codice, un bug di `SensitivityAnalysis.m` che non tocca i risultati (punto 5).

**Svolgimento.**

1. **Controllo del riferimento in `Output_folder`, prima di iniziare.** h0 = 0.282 m; tutte le stazioni: RMSE HM 0.3316, MM 0.3356. Corrisponde al run del 01/12/2026.
2. **Run di prova `SensitivityAnalysis({'other_sol_104_582'})`: superato.**
   - Il log contiene il warning "Sensitivity override active" e le righe "Bif 104: force_other_solution, psi 0.348 -> 0.750" e "Bif 582: force_other_solution, psi 0.483 -> 0.859".
   - Alla fine `current_override.m` non c'era più, e `sensitivity_summary.csv` aveva 2 righe (reference, other_sol_104_582).
   - Un primo tentativo di prova era stato interrotto dalla chiusura della sessione: aveva lasciato `current_override.m` e gli output del modulo morfodinamico della variante. Ho cancellato il file, rifatto `MorphodynamicModule` e `ModuleComparison` con il config e controllato che gli output fossero di nuovo quelli di riferimento (CSV dei gruppi e delle metriche MM identici byte per byte, h0 0.282). Poi ho ripetuto la prova.
3. **Analisi completa `SensitivityAnalysis`:** 121 min (14:46–16:48). Il run `dx_20` è fallito, gli altri 15 sono finiti senza errori. Poiché è fallito un run a tre script, alla fine ho rilanciato `SensitivityAnalysis({'reference_rerun'})` (11.3 min, 16:49–17:00, nessun errore; la riga `reference_rerun` è uguale a quella del run completo, nei CSV e nei ψ).
4. **Riga "reference" ricostruita: errore di procedura mio.**
   - Il run di prova è solo morfodinamico, quindi aveva lasciato in `03_MorphodynamicModule` e `04_Validation` gli output della variante `other_sol_104_582`. Non ho ripristinato il riferimento prima dell'analisi completa.
   - L'analisi completa, senza argomenti, salva come riga "reference" le metriche degli output presenti in `Output_folder` all'avvio: la riga risultava quindi identica a `other_sol_104_582` in tutte le colonne (per esempio RMSE MM 0.3290 invece di 0.3356).
   - Gli altri run non ne sono toccati. Ogni run solo morfodinamico rifà `MorphodynamicModule` e `ModuleComparison` a partire dagli output idraulici, che la prova non aveva modificato; i run a tre script rifanno tutto.
   - Ho sostituito la riga "reference" di `sensitivity_summary.csv` e `sensitivity_nodes.csv` con quella calcolata dallo stesso script nel run di prova. Quella riga era stata calcolata sugli output di riferimento verificati al punto 1 ed è identica, colonna per colonna, a `reference_rerun` (differenza 0).
5. **Bug corretto in `SensitivityAnalysis.m`** (03/12/2026, commit 4549a91).
   - **Sintomo:** il rilancio di `SensitivityAnalysis({'reference_rerun'})` aveva svuotato la colonna `value` di quattro righe già scritte: `reference` (`-`), `node_width_mask` (`mask`), `choice_wider_mask` (`wider_mask`) e `other_sol_104_582` (`[104 582]`). Nessun numero era cambiato.
   - **Causa:** quando i file dei risultati esistono già e si ripetono solo alcuni run, lo script li rilegge con `readtable`, che riconosceva `value` come colonna numerica. I valori che non sono numeri diventavano NaN e venivano riscritti vuoti.
   - **Correzione:** le colonne di testo (`run`, `chain`, `parameter`, `value`, `psi_nodes`; `run`, `type` nel file dei nodi) sono lette come testo, con `detectImportOptions` + `setvartype`.
   - **Verifica:** rilettura e riscrittura dei due CSV completi in MATLAB, uguali all'originale campo per campo.
   - **Effetto sui risultati:** nessuno. I CSV finali sono quelli del run completo (formattazione originale), con la riga `reference` ricostruita come al punto 4.

**Risultati** (stazioni nell'area corretta; MM − HM = differenza di RMSE, tra parentesi l'intervallo al 95% dal bootstrap delle stazioni; S_b/S0 sui nodi asimmetrici e bilanciati; P95 = 95° percentile di |MM − HM| sulla mappa).

| Run | Valore | Tutte: RMSE HM | RMSE MM | RMSE baseline | ME HM | Multi-thread (all types): RMSE HM | RMSE MM | MM − HM [IC 95%] | Altri multi-thread: MM − HM [IC 95%] | h0 [m] | Nodi asimmetrici | S_b/S0 min | S_b/S0 max | P95 MM − HM [m] |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| reference | - | 0.3316 | 0.3356 | 0.4014 | +0.251 | 0.3319 | 0.3552 | +0.0233 [−0.0011, +0.0413] | +0.0420 [+0.0093, +0.0574] | 0.282 | 9 | 0.57 | 1.00 | 0.066 |
| alpha_2 | 2 | 0.3316 | 0.3282 | 0.4014 | +0.251 | 0.3319 | 0.3108 | −0.0212 [−0.0428, +0.0201] | −0.0275 [−0.0596, +0.1178] | 0.282 | 10 | 0.57 | 0.99 | 0.076 |
| alpha_6 | 6 | 0.3316 | 0.3339 | 0.4014 | +0.251 | 0.3319 | 0.3459 | +0.0139 [−0.0022, +0.0254] | +0.0235 [−0.0044, +0.0325] | 0.282 | 5 | 0.67 | 1.00 | 0.048 |
| node_width_mask | mask | 0.3316 | 0.3303 | 0.4014 | +0.251 | 0.3319 | 0.3242 | −0.0077 [−0.0177, +0.0077] | −0.0116 [−0.0241, +0.0297] | 0.282 | 2 | 0.93 | 1.00 | 0.051 |
| L_node_200 | 200 | 0.3316 | 0.3348 | 0.4014 | +0.251 | 0.3319 | 0.3523 | +0.0204 [+0.0081, +0.0344] | +0.0189 [+0.0038, +0.0424] | 0.282 | 7 | 0.70 | 1.00 | 0.051 |
| L_node_800 | 800 | 0.3316 | 0.3319 | 0.4014 | +0.251 | 0.3319 | 0.3344 | +0.0024 [−0.0244, +0.0334] | +0.0008 [−0.0417, +0.0900] | 0.282 | 9 | 0.67 | 1.00 | 0.061 |
| S_floor_0.10 | 0.10 | 0.3316 | 0.3356 | 0.4014 | +0.251 | 0.3319 | 0.3552 | +0.0233 [−0.0011, +0.0413] | +0.0420 [+0.0093, +0.0574] | 0.282 | 10 | 0.57 | 1.00 | 0.066 |
| choice_wider_mask | wider_mask | 0.3316 | 0.3316 | 0.4014 | +0.251 | 0.3319 | 0.3319 | +0.0000 [−0.0254, +0.0346] | +0.0020 [−0.0391, +0.0827] | 0.282 | 9 | 0.70 | 1.00 | 0.087 |
| other_sol_104_582 | [104 582] | 0.3316 | 0.3290 | 0.4014 | +0.251 | 0.3319 | 0.3168 | −0.0151 [−0.0332, +0.0173] | −0.0259 [−0.0489, +0.0816] | 0.282 | 9 | 0.70 | 1.00 | 0.080 |
| n_0.025 | 0.025 | 0.3587 | 0.3619 | 0.4246 | +0.286 | 0.3537 | 0.3727 | +0.0190 [−0.0024, +0.0344] | +0.0331 [−0.0218, +0.0479] | 0.253 | 9 | 0.57 | 1.00 | 0.055 |
| n_0.035 | 0.035 | 0.3080 | 0.3096 | 0.3805 | +0.217 | 0.3132 | 0.3233 | +0.0100 [−0.0228, +0.0381] | +0.0214 [−0.0371, +0.0602] | 0.309 | 9 | 0.56 | 1.00 | 0.077 |
| n_0.040 | 0.040 | 0.2876 | 0.2835 | 0.3615 | +0.186 | 0.2972 | 0.2734 | −0.0238 [−0.0424, +0.0078] | −0.0333 [−0.0578, +0.0548] | 0.335 | 9 | 0.68 | 1.00 | 0.098 |
| dx_5 | 5 | 0.3410 | 0.3366 | 0.4013 | +0.253 | 0.3651 | 0.3403 | −0.0247 [−0.0488, +0.0029] | −0.0335 [−0.0648, +0.0477] | 0.282 | 7 | 0.80 | 1.00 | 0.091 |
| dx_20 | 20 | fallito | | | | | | | | | | | | |
| glitch_tol_0.10 | 0.10 | 0.3353 | 0.3394 | 0.4014 | +0.253 | 0.3320 | 0.3554 | +0.0234 [−0.0007, +0.0415] | +0.0423 [+0.0093, +0.0579] | 0.282 | 9 | 0.57 | 1.00 | 0.066 |
| glitch_tol_0.30 | 0.30 | 0.3316 | 0.3356 | 0.4014 | +0.251 | 0.3319 | 0.3552 | +0.0233 [−0.0011, +0.0413] | +0.0420 [+0.0093, +0.0574] | 0.282 | 9 | 0.57 | 1.00 | 0.066 |
| reference_rerun | - | 0.3316 | 0.3356 | 0.4014 | +0.251 | 0.3319 | 0.3552 | +0.0233 [−0.0011, +0.0413] | +0.0420 [+0.0093, +0.0574] | 0.282 | 9 | 0.57 | 1.00 | 0.066 |

Il riferimento ha 9 nodi asimmetrici (104, 203, 242, 467, 582, 643, 1068, 1291, 1367) e 1 bilanciato (13), più 364 e 815 senza portata. Nei documenti era scritto "10 asimmetrici": errore di conteggio, corretto il 03/12/2026.

**Nodi in cui ψ cambia** (da `sensitivity_nodes.csv`, |Δψ| ≥ 0.01 o cambio di tipo rispetto al riferimento; tra parentesi S_b/S0). Riferimento: 104 ψ 0.35, 203 0.53, 242 0.78, 467 0.72, 582 0.48, 643 0.46, 1068 0.79, 1291 0.66, 1367 0.23 (asimmetrici), 13 0.73 (bilanciato). 364 e 815 sono senza portata in tutti i run.

Nodi 104 e 582: l'altra soluzione asimmetrica del riferimento ha ψ 0.75 (104) e 0.86 (582), come nel run `other_sol_104_582`. Indico come "riferimento" o "altra" la soluzione con ψ più vicino a 0.35/0.48 oppure a 0.75/0.86, e come "intermedia" quella che non sta entro 0.10 da nessuno dei due valori.

| Run | Nodi in cui ψ cambia | 104 | 582 |
| --- | --- | --- | --- |
| alpha_2 (α = 2) | 104 0.35→0.83 (0.81→0.83); 203 0.53→0.64 (0.85→0.70); 242 0.78→0.85 (0.89→0.83); 467 0.72→0.79 (0.99→0.93); 582 0.48→0.90 (0.57→0.93); 643 0.46→0.34 (0.69→0.57); 1068 0.79→0.85 (1.00→0.97); 1291 0.66→0.76 (0.98→0.90); 1367 0.23→0.15 (1.00→0.96); 13 bilanciato 0.73 → asimmetrico 0.78 (1.00→0.99) | altra (0.83) | altra (0.90) |
| alpha_6 (α = 6) | 104 0.35→0.42 (0.81→0.89); 203 0.53→0.45 (0.85→0.95); 242 0.78→0.73 (0.89→0.94); 467 asimmetrico 0.72 → bilanciato 0.68; 582 0.48→0.56 (0.57→0.67); 643 0.46→0.53 (0.69→0.76); 1068 asimmetrico 0.79 → bilanciato 0.79; 1291 asimmetrico 0.66 → bilanciato 0.61; 1367 asimmetrico 0.23 → bilanciato 0.24 | riferimento (0.42) | riferimento (0.56) |
| node_width_mask | 104 0.35→0.56 (0.81→0.96); 582 0.48→0.77 (0.57→0.93); diventano bilanciati 203 (0.53→0.40), 242 (0.78→0.74), 467 (0.72→0.68), 643 (0.46→0.45), 1068 (0.79→0.81), 1291 (0.66→0.76), 1367 (0.23→0.30); 13 resta bilanciato, 0.73→0.64 | intermedia (0.56) | altra (0.77) |
| L_node_200 | 203 0.53→0.55; 467 0.72→0.57 (0.99→0.89); 582 0.48→0.64 (0.57→0.80); 643 0.46→0.38 (0.69→0.70); 1068 asimmetrico 0.79 → bilanciato 0.59; 1367 asimmetrico 0.23 → bilanciato 0.24 | riferimento (0.35) | intermedia (0.64) |
| L_node_800 | 104 0.35→0.36; 203 0.53→0.63 (0.85→0.82); 242 0.78→0.85 (0.89→0.93); 467 0.72→0.64; 582 0.48→0.87 (0.57→0.96); 643 0.46→0.38 (0.69→0.67); 1068 0.79→0.75; 1291 0.66→0.65 | riferimento (0.36) | altra (0.87) |
| S_floor_0.10 | 1291 0.66→0.68 (0.98→0.97); 13 bilanciato 0.73 → asimmetrico 0.65 (1.00→0.93) | riferimento (0.35) | riferimento (0.48) |
| choice_wider_mask | 203 0.53→0.28 (0.85→0.96); 582 0.48→0.86 (0.57→0.97) | riferimento (0.35) | altra (0.86) |
| other_sol_104_582 | 104 0.35→0.75 (0.81→0.90); 582 0.48→0.86 (0.57→0.97) | altra (0.75) | altra (0.86) |

Per completezza, nei run a tre script: in `n_0.025`, `glitch_tol_0.10` e `glitch_tol_0.30` nessun nodo cambia; in `n_0.035` cambiano 104 (0.35→0.74) e 242 (0.78→0.70); in `n_0.040` cambiano 104 (→0.72), 242 (→0.70), 582 (→0.87) e 1367 (0.23→0.40). Le righe di `dx_5` non sono confrontabili nodo per nodo con il riferimento, perché con un altro `dx` cambiano gli ID delle sezioni. In `dx_5` i ψ sono 207:0.50, 402:0.57, 480:0.68, 1155:0.80, 1276:0.26, 2565:0.69 e 2717:0.43 (asimmetrici), 926:0.65, 2120:0.80 e 26:0.51 (bilanciati); 722 e 1616 sono senza portata.

**`other_sol_104_582`: errore medio alle stazioni dei nodi 104, 582 e 643** (`other_sol_104_582/GNSS_module_comparison_stations.csv`; portate dei segmenti da `discharge_balance_segments.csv`), confrontato con la tabella della §9.16 (riferimento):

| Nodo | Ramo | Stazione | ME HM | Q MM riferimento → altra soluzione [m³/s] | ME MM riferimento (§9.16) | ME MM altra soluzione |
| --- | --- | --- | --- | --- | --- | --- |
| 104 | 1 | s007-t06 | +0.52 | 3.74 → 8.07 | +0.57 | +0.48 |
| 104 | 2 | s007-t07 | −0.09 | 7.02 → 2.69 | −0.16 | +0.00 |
| 104 | 2 | s008 | +0.02 | 7.02 → 2.69 | −0.07 | +0.13 |
| 582 | 1 | s045 | +0.69 | 5.20 → 9.24 | +0.76 | +0.63 |
| 582 | 2 | s044 | −0.05 | 5.56 → 1.52 | −0.17 | +0.10 |
| 582 | 2 | s047 | +0.12 | 5.56 → 1.52 | +0.04 | +0.22 |
| 643 | 2 | s046 | +0.16 | 2.82 → 4.94 | +0.26 | +0.15 |

Le portate HM non cambiano (5.79 / 4.97 al nodo 104, 7.18 / 3.58 al nodo 582, 4.64 nel segmento 24).

**Lettura dei risultati (03/12/2026).**

- **Baseline senza rete:** il modulo idraulico resta migliore della baseline di 6.6–7.4 cm di RMSE su tutte le stazioni, per ogni valore di n (0.025: 6.6; 0.030: 7.0; 0.035: 7.3; 0.040: 7.4 cm). Il contributo della rete non dipende dalla scabrezza.
- **Scabrezza:** è il parametro che pesa di più. Da n = 0.025 a 0.040 l'RMSE del modulo idraulico scende da 0.359 a 0.288 m e l'errore medio da +0.286 a +0.186 m, in modo monotono: il valore migliore è al bordo dell'intervallo. Una n più alta dà tiranti più grandi e compensa in parte l'errore medio positivo; scegliere n sulle misure vorrebbe dire tararla sui dati di validazione.
- **MM − HM nel multi-thread** va da −2.5 a +2.3 cm e cambia segno; nessun intervallo al 95% esclude lo zero a favore di MM (solo `L_node_200` lo esclude, a favore di HM: +2.0 cm [+0.8, +3.4]). Il segno segue la soluzione scelta ai nodi 104 e 582:

| Soluzione ai nodi 104 e 582 | Run | MM − HM multi-thread |
| --- | --- | --- |
| quella del riferimento a entrambi | reference, S_floor_0.10, glitch_tol 0.10 e 0.30, n_0.025, alpha_6 | da +1.4 a +2.3 cm |
| riferimento al 104, intermedia al 582 | L_node_200 | +2.0 cm |
| l'altra (o intermedia) a uno dei due | n_0.035, L_node_800, choice_wider_mask, node_width_mask | da −0.8 a +1.0 cm |
| l'altra a entrambi | alpha_2, other_sol_104_582, n_0.040 | da −2.4 a −1.5 cm |

- **Nodi asimmetrici:** da 2 (larghezza al nodo dalla maschera) a 10 (α = 2, `S_floor_0.10`); con α = 6 sono 5. Non solo il ramo dominante, ma anche l'asimmetria del nodo dipende da α e dalla larghezza al nodo.
- **`dx`:** con 5 m cambia anche il modulo idraulico nel multi-thread (RMSE HM 0.365 contro 0.332); con 20 m il pre-processing non ricostruisce la rete (sotto).
- **Robusti:** `glitch_tol` (al massimo +0.4 cm) e `S_floor_prctile` (nessun effetto sulle stazioni: al nodo 13 ψ passa da 0.73 a 0.65, ma sui rami 1 e 2 non ci sono stazioni). Il P95 della mappa MM − HM resta tra 0.05 e 0.10 m.

**Tempi.**
- Run solo morfodinamici: 5.5–5.8 min (alpha_2 5.8; alpha_6, node_width_mask, L_node_200, L_node_800 e S_floor_0.10 5.5; choice_wider_mask e other_sol_104_582 5.6).
- Run a tre script: n_0.025 10.7, n_0.035 10.7, n_0.040 10.8, dx_5 12.1, dx_20 0.3 (fallito), glitch_tol_0.10 10.8, glitch_tol_0.30 10.8, reference_rerun 11.0.
- Run di prova: 5.6 min. reference_rerun ripetuto da solo: 11.3 min.

**Errore di `dx_20`.**

```
Sensitivity run dx_20 FAILED: Segment 11: discharge of the upstream segment (9) not computed yet. Topological order error.
```

Con sezioni ogni 20 m il pre-processing trova 4 testate di rete senza segmento a monte (righe 1, 7, 8, 10 = segmenti 0, 6, 7, 9; nel riferimento la testata è una sola). Lo segnala il warning "Found 4 network heads with no upstream segment". Il modulo idraulico salta i segmenti 6, 7 e 9 ("network head: upstream discharge not defined. Section skipped"), poi si ferma al segmento 11, che ha il 9 a monte. Il codice si è fermato con il suo controllo; non è stato corretto niente. La riga `dx_20` dei CSV è vuota (ok = 0).

**Warning nuovi rispetto a `reference_rerun`** (a parte "Sensitivity override active", presente in tutte le varianti come previsto):
- `dx_20`: le testate multiple e le sezioni saltate descritte sopra;
- `dx_5`: "Section 207: W_bf = 2.64 m < W_old = 19.00 m -> W_bf = W_old", e "Exported image displays axes toolbar" (già noto da run precedenti);
- `glitch_tol_0.10`: "Exported image displays axes toolbar".

Gli altri run hanno solo tipi di warning presenti anche nel riferimento. Sezioni corrette come glitch: 2 nel riferimento e con `glitch_tol` = 0.30, 7 con `glitch_tol` = 0.10 (ID 148, 370, 726, 1104, 1233, 1237, 1350).

**Controlli finali: tutti superati.**
- **`reference_rerun` uguale a `reference`:** differenza 0 in tutti gli RMSE e gli errori medi di tutti i gruppi, e in h0, P95, nodi asimmetrici e S_b/S0. Anche ψ, tipo e S_b/S0 dei 12 nodi in `sensitivity_nodes.csv` sono identici.
- **`current_override.m`:** non esiste.
- **`Output_folder` contiene di nuovo il riferimento:** h0 = 0.282 m; tutte le stazioni RMSE HM 0.3316, MM 0.3356; multi-thread (all types) 0.3319 / 0.3552.

---

## Run del 01/12/2026 — nuovo riferimento

Teoria metodologica §9.16 (baseline: §9.15).

**Cosa cambiava** (deciso il 30/11). ADCP diradati a 1.5 m (`adcp_min_spacing` = 1.5 nel config); nuovo gruppo "multi-thread (all types)" in `compare_modules_gnss` e `baseline_uniform_depth`; baseline senza rete (sezione 6 di `ModuleComparison`, primo run di questa funzione).

**Esito.** Primo tentativo: `Preprocessing_HydraulicModule.m` e `MorphodynamicModule.m` senza errori, `ModuleComparison.m` fermato con un errore alla sezione 6 (sotto). Corretta la sezione 6 di `ModuleComparison.m` e il commento di `wetarea_file` nel config, poi rilanciato solo `ModuleComparison.m` (HM e MM non dipendono dalla modifica): nessun errore, nessun warning. Il log stampa "Wet-area mask on the raw DTM grid: 1992156 wet pixels, all inside the DTM." La correzione è su GitHub dal 01/12/2026 (commit a72bec3): `Final` locale e GitHub sono di nuovo identici.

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

**Correzione** (01/12/2026, approvata). Nella sezione 6 di `ModuleComparison.m` l'`assert` sulla dimensione è sostituito dallo stesso passaggio sulle coordinate del pre-processing: i pixel bagnati sono portati sulla griglia del DTM grezzo, con tre controlli (stesso passo di 0.5 m, nessun pixel fuori dal DTM, nessuno scarto dai nodi). A `baseline_uniform_depth` si passa la maschera sulla griglia del DTM; il riferimento della maschera serve solo per l'area della cella, perché quello del DTM è di tipo postings e non ha `CellExtentInWorldX`. Nel config il commento di `wetarea_file` ora dice: stesso pixel del DTM, estensione maggiore. La riesportazione della maschera è stata scartata: gli altri moduli leggono già bene quella attuale.

**Diradamento degli ADCP.** Il log riporta "ADCP: 8 transects, 1024 points (128 kept, minimum spacing 1.50 m)", come atteso. I punti GNSS sono identici al run del 20/11 sera (1002 righe uguali nei file dei residui di HM e MM). Nel totale i punti ADCP passano dal 51% all'11%.

**Warning.** Quelli di HM e MM sono identici al 20/11 sera. In `ModuleComparison` non compare più il warning sulla barra degli assi nelle figure esportate; non ci sono warning nuovi.

**Nodi.** Identici al 20/11 sera (il codice dei due moduli non è cambiato): 9 nodi asimmetrici, il nodo di testa 13 bilanciato (ψ = 0.73), 364 e 815 senza portata; S_b 0.57–1.00 S₀; bilancio chiuso, 10.76 m³/s all'uscita.

**Validazione** (punti dentro l'area corretta, intervalli al 95% dal bootstrap delle stazioni):

| Insieme | 20/11 sera: RMSE HM / MM, errore medio | 01/12/2026: RMSE HM / MM, errore medio | Punti |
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

**Stazioni del canale singolo non pari tra i moduli** (verificato il 02/12/2026): s006 (+0.26 cm) e s015-t30 (−0.37 cm). Il DTM corretto interpola i punti di tutte le sezioni (`scatteredInterpolant`, metodo `natural`), quindi vicino a un nodo i pixel del canale singolo risentono delle sezioni dei rami, dove la portata dei due moduli è diversa: a s006 differiscono di 0.4–2.6 cm solo i 4 punti verso la confluenza 166, a s015-t30 (sul nodo 1068) i punti vicini ai tratti 31 e 32, fino a 1.3 cm. Nessun effetto sui risultati; codice invariato; si dichiara nei Methods (Teoria §9.16, punto 23 della §9.4).

**Decisioni dopo il run** (Elisa, 02/12/2026):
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
