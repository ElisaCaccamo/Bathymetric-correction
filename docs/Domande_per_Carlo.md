# Domande per Carlo

Per ognuna: il contesto, la domanda, e dove serve le opzioni considerate. Prima le domande ancora aperte, poi quelle con risposta (riviste il 30/11) (di Carlo, o che ci siamo date da sole, "Risposta Elisa").

## Domande aperte

**4. Regola di scelta tra le soluzioni asimmetriche.**

*Contesto: perché serve una regola.* Nei nodi con rapporto di forma $\beta$ sopra il valore critico il sistema del nodo (forma BRT, §9.1) ha tre soluzioni di equilibrio: una bilanciata, instabile, e due asimmetriche quasi speculari, una con più portata nel ramo 1 e l'altra nel ramo 2. La teoria dice che il nodo è asimmetrico e quanto, ma non quale ramo prevale: dipende dalla storia del nodo, che un modello di equilibrio non contiene. Il codice sceglie quindi con una regola esterna alla teoria: la soluzione asimmetrica con $\psi$ più vicina a $\psi_{hyd}$, la quota di portata del ramo 1 nel modulo idraulico al volo. Al volo il modulo morfodinamico agisce solo tramite $\psi$ (domanda 9), quindi questa scelta decide tutta la differenza tra i due moduli.

*Contesto: dove la regola non decide.* Soluzioni asimmetriche nel run di riferimento del 01/12/2026 ($\psi$ = quota di portata del ramo 1; distanza da $\psi_{hyd}$ tra parentesi). Dal 20/11 sera gli ID dei nodi sono scesi di 2: 205, 584 e 645 sono ora 203, 582 e 643.

| Nodo | $\psi_{hyd}$ | Soluzione scelta | Altra soluzione asimmetrica | Nota |
| --- | --- | --- | --- | --- |
| 104 | 0.54 | 0.35 (0.19) | 0.75 (0.21) | quasi equidistanti |
| 582 | 0.67 | 0.48 (0.187) | 0.86 (0.189) | equidistanti: la scelta è di fatto casuale |
| 203 | 0.74 | 0.53 (0.21) | 0.28 (0.46) | nessuna vicina a $\psi_{hyd}$ |
| 643 | 0.35 | 0.46 (0.11) | 0.82 (0.47) | nessuna vicina a $\psi_{hyd}$ |
| 242, 467, 1068, 1291, 1367 | | | | la soluzione scelta è chiaramente la più vicina (differenza delle distanze 0.07–0.38) |

*Contesto: cosa dicono le misure.* Le portate dei rami non sono state misurate; si hanno solo le quote del fondo nelle stazioni sui rami. In una stazione su un ramo i due moduli hanno la stessa larghezza, pendenza e scabrezza: cambia solo la portata del ramo, quindi il tirante e la quota del fondo. Se il fondo del modulo idraulico è più alto di quello misurato (errore medio positivo), più portata nel ramo lo avvicinerebbe alle misure; se è più basso, meno portata. Confronto con le portate del modulo morfodinamico (run del 01/12/2026):

| Nodo | Ramo (tratto) | Stazione | Errore medio HM [m] | Portata HM → MM [m³/s] | Errore medio MM [m] | La portata di MM va nella direzione delle misure? |
| --- | --- | --- | --- | --- | --- | --- |
| 104 | 1 (4 → 6) | s007-t06 | +0.52 | 5.79 → 3.74 | +0.57 | no |
| 104 | 2 (5 → 7) | s007-t07 | −0.09 | 4.97 → 7.02 | −0.16 | no |
| 104 | 2 (5 → 7) | s008 | +0.02 | 4.97 → 7.02 | −0.07 | sì, ma supera le misure |
| 582 | 1 (21 → 22) | s045 | +0.69 | 7.18 → 5.20 | +0.76 | no |
| 582 | 2 (25 → 26) | s044 | −0.05 | 3.58 → 5.56 | −0.17 | no |
| 582 | 2 (25 → 26) | s047 | +0.12 | 3.58 → 5.56 | +0.04 | sì |
| 643 | 2 (24) | s046 | +0.16 | 4.64 → 2.82 | +0.26 | no |

Su tutte le 14 stazioni dei tratti a canali multipli il modulo morfodinamico sposta la portata nella direzione delle misure in 7; negli altri tratti multi-thread (nodi 104 e 582) in 2 su 6, ed è lì che è più lontano dalle misure del modulo idraulico (MM − HM +4.2 cm [+0.9, +5.7]). Ai nodi 104 e 582 la soluzione non scelta (0.75 e 0.86) sposterebbe la portata nella direzione delle misure. Limiti dell'indicazione: una o due stazioni per ramo, e i residui più grandi (s007-t06 +0.52 m, s045 +0.69 m) vengono probabilmente dalle pozze (§9.11), non dalla portata. È un limite del metodo, non solo della regola: dove le due soluzioni asimmetriche sono equidistanti da $\psi_{hyd}$ il metodo non sa decidere quale ramo prevale.

*Contesto: cosa dice l'analisi di sensitività (03/12/2026).* Nella sensitività (un parametro alla volta attorno al run del 01/12/2026) la differenza di RMSE MM − HM sulle 14 stazioni a canali multipli va da −2.5 a +2.3 cm, e il segno segue la soluzione scelta ai nodi 104 e 582:

| Soluzione ai nodi 104 e 582 | Run | MM − HM |
| --- | --- | --- |
| quella del riferimento a entrambi | riferimento, $\alpha$ = 6, $n$ = 0.025, `glitch_tol`, `S_floor_prctile` | da +1.4 a +2.3 cm |
| l'altra (o intermedia) a uno dei due | $n$ = 0.035, `L_node` 200 e 800 m, regola `wider_mask`, larghezza al nodo dalla maschera, `dx` = 5 m | da −2.5 a +2.0 cm |
| l'altra a entrambi | $\alpha$ = 2, altra soluzione imposta, $n$ = 0.040, `dx` = 20 m (run del 15/12/2026: ψ = 0.71 al 104 e 0.88 al 582) | da −2.4 a −0.2 cm |

Nessun intervallo al 95% esclude lo zero a favore di MM. Con l'altra soluzione imposta ai nodi 104 e 582 l'errore medio si avvicina a zero in 5 delle 7 stazioni della tabella sopra (per esempio s007-t07 da −0.16 a 0.00 m, s044 da −0.17 a +0.10 m) e se ne allontana in s008 (da −0.07 a +0.13 m) e s047 (da +0.04 a +0.22 m). Inoltre il numero di nodi asimmetrici va da 2 a 10 secondo $\alpha$ e la larghezza al nodo: con la larghezza della maschera al volo invece di quella bankfull 7 nodi su 9 diventano bilanciati. Quindi anche l'asimmetria, non solo il ramo dominante, dipende dai parametri del nodo. Il run del 15/12/2026 aggiunge il passo tra le sezioni: a parità di metodo, con `dx` = 20 m i nodi 104 e 582 prendono l'altra soluzione e con `dx` = 5 m i nodi asimmetrici sono 7; la scelta a quei due nodi cambia con quasi ogni parametro provato.

*Domanda.*
- $\psi_{hyd}$, che descrive la ripartizione alla portata del volo, è un riferimento adeguato per scegliere tra equilibri che si formano a bankfull?
- Se no, quale criterio usare? Alternative: la soluzione in cui il ramo più basso nel DTM porta più portata; quella coerente con il ramo più largo nella maschera. Le misure del fondo non si possono usare per scegliere, perché servono alla validazione.
- Quando le due soluzioni sono quasi equidistanti da $\psi_{hyd}$ (104, 582), conviene una regola diversa, per esempio tenere la ripartizione del modulo idraulico e dichiarare il nodo indeterminato?
- Nella sensitività (domanda 8) è previsto un run con l'altra soluzione asimmetrica ai nodi 104 e 582 (deciso da Elisa il 02/12/2026): basta, o servono anche le alternative sopra?
- Visto che l'asimmetria stessa dipende da $\alpha$ e dalla larghezza al nodo (sensitività del 03/12/2026), come conviene presentare nel paper cosa il metodo determina al nodo?

**11. Scabrezza: valore di $n$ e come giustificarlo.**

*Contesto: dove entra $n$.* Il coefficiente di Manning è unico per tutta la rete ($n$ = 0.030 nel config) e non è stato tarato. Entra in tutte le parti del metodo:
- nel modulo idraulico, nel tirante di moto uniforme di ogni sezione alla portata del volo, quindi direttamente nella quota del fondo ricostruita, e nella ripartizione $\psi_{hyd}$ ai nodi;
- nel modulo morfodinamico, nella portata bankfull della madre, $`Q_{bf}=W_0\,D_0^{5/3}\sqrt{S_0}/n`$, e nel moto uniforme dei rami del sistema BRT (§9.1);
- nella baseline senza rete, $`h_0=(Q\,n/(W\sqrt{S}))^{3/5}`$.

*Contesto: cosa dice la sensitività (03/12/2026, §9.17).* Tra i parametri provati $n$ è quello che pesa di più. Su tutte le 59 stazioni:

| $n$ | RMSE HM [m] | Errore medio HM [m] | RMSE baseline [m] | Baseline − HM [cm] | MM − HM multi-thread [cm] |
| --- | --- | --- | --- | --- | --- |
| 0.025 | 0.359 | +0.286 | 0.425 | 6.6 | +1.9 |
| 0.030 (riferimento) | 0.332 | +0.251 | 0.401 | 7.0 | +2.3 |
| 0.035 | 0.308 | +0.217 | 0.381 | 7.3 | +1.0 |
| 0.040 | 0.288 | +0.186 | 0.362 | 7.4 | −2.4 |

L'errore scende in modo monotono e il valore migliore è all'estremo dell'intervallo provato: una $n$ più alta dà tiranti più grandi e compensa in parte l'errore medio positivo (§9.11, dovuto soprattutto alle pozze). Il vantaggio del modulo idraulico sulla baseline non dipende da $n$ (6.6–7.4 cm). Con $n$ = 0.040 cambia invece la soluzione scelta ai nodi 104 e 582 (diventa l'altra, domanda 4) e MM − HM cambia segno. Scegliere $n$ guardando questa tabella vorrebbe dire tararla sulle misure di validazione, che non si può fare.

*Contesto: stime di $n$ dalla granulometria, senza usare le misure.* Campioni del config (Pratoregio e San Benigno, 2019): $d_{50}$ = 0.055 e 0.066 m, $d_{84}$ = 0.12 m.
- Strickler, $`n=d_{50}^{1/6}/21.1`$: 0.029–0.030. È la scabrezza dei soli grani, valida quando la sommergenza relativa $R/d_{84}$ è alta; il valore attuale corrisponde a questa.
- Limerinos (1970), in unità SI $`n=0.113\,R^{1/6}/(1.16+2\log_{10}(R/d_{84}))`$: 0.048 con $R$ = 0.28 m (tirante della baseline), 0.044 con 0.40 m, 0.041 con 0.60 m. Tarata per $R$ > 0.31 m.
- Ferguson (2007), legge a potenza variabile, $`U/u_*=a_1a_2(R/d_{84})/\sqrt{a_1^2+a_2^2(R/d_{84})^{5/3}}`$ con $a_1$ = 6.5, $a_2$ = 2.5, da cui $`n=R^{1/6}/(\sqrt{g}\,U/u_*)`$: 0.056, 0.048 e 0.042 agli stessi $R$.

Al volo $R/d_{84}$ è circa 2–5: in queste condizioni la resistenza è più alta della scabrezza dei grani e le leggi di resistenza danno $n$ sopra l'intervallo provato nella sensitività. A bankfull il tirante è più grande, quindi le stesse leggi danno valori più vicini a quello dei grani: con una sola $n$ il metodo usa la stessa scabrezza in due condizioni (volo e bankfull) in cui la resistenza è diversa.

*Opzioni considerate.*
- **(a) Tenere $n$ = 0.030**, dichiarata come scabrezza dei grani (Strickler), con la curva di sensitività nel paper e la nota che al volo la resistenza è probabilmente sottostimata. Nessun nuovo run. Rischio: un revisore può chiedere perché non si usa una legge per sommergenza bassa quando la granulometria c'è.
- **(b) Un solo valore da una legge di resistenza al tirante tipico del volo** (circa 0.044–0.048), fissato prima di guardare la validazione e dichiarato con la formula. Fisicamente giustificato e non tarato. Richiede un nuovo run di riferimento e di rifare l'analisi di sensitività attorno al nuovo valore (circa 2 ore e mezza di calcolo con Claude Code, sotto). Resta il problema del bankfull, dove un valore pensato per il volo è troppo alto.
- **(c) $n$ diversa in ogni sezione, calcolata dal suo tirante** con la legge di Ferguson (2007), al volo e a bankfull. È la soluzione più coerente: le pozze avrebbero $n$ più bassa, le zone basse più alta, e il bankfull userebbe la sua resistenza. Richiede di modificare i due moduli ($n$ diventa un'incognita insieme al tirante) e di rifare riferimento e sensitività.

*Se si sceglie (b) o (c): cosa succede alla sensitività.* L'analisi resta, ma va rifatta tutta attorno al nuovo riferimento: $n$ entra in $\psi_{hyd}$, nella portata bankfull e nel moto uniforme dei rami, quindi cambiano la soluzione scelta ai nodi (con $n$ = 0.040 cambia ai nodi 104 e 582) e i confronti MM − HM di tutte le varianti. Per $n$ stessa le varianti diventano il valore dei grani (0.030) e quelli delle due leggi di resistenza; con la (c), il coefficiente della legge ($a_1$, $a_2$ di Ferguson, o Limerinos al posto di Ferguson). I risultati del 03/12/2026 restano come prova del metodo, non come sensitività del riferimento del paper.

*Domanda.*
- Quale opzione: (a), (b) o (c)? Oppure (a) nel paper e (b) nella Discussion come verifica?
- Se (b): quale legge (Limerinos o Ferguson) e a quale tirante di riferimento (quello della baseline, il tirante medio del modulo idraulico, la mediana delle sezioni)?
- Va considerato anche che a bankfull serve una $n$ diversa da quella del volo?

**2. Fonte del coefficiente $`\theta^*_{BF}=1.62\,\theta^*_c`$.**

*Contesto.* Il tirante bankfull della madre è il tirante di Shields $`D_S=1.62\,\theta^*_c\Delta d_{50}/S_0`$, limitato dal livello di sfioro del transetto e mai sotto il tirante critico $`D_c=\theta^*_c\Delta d_{50}/S_0`$ (§9.1). Nel run del 18/11 sera il limite che decide è: tirante critico (sponde più basse di $D_c$) in 5 madri su 10, Shields pieno in 2, livello di sfioro in 3. La fonte del coefficiente 1.62 non è documentata; un riferimento possibile è Parker et al. (2007), che esprimono la geometria bankfull dei fiumi ghiaiosi a canale singolo tramite il rapporto tra Shields bankfull e Shields critico.

*Domanda.* Da quale riferimento viene 1.62?

**3. Portata bankfull non coerente lungo la rete.**

*Contesto.* Ogni nodo calcola la sua portata bankfull localmente, con il moto uniforme della madre a larghezza, tirante e pendenza bankfull. I valori non sono coerenti lungo la rete. Run di riferimento del 01/12/2026 (numerazione attuale dei nodi, dal 20/11 sera; prima gli ID erano più alti di 2): 13: 301, 104: 127, 203: 330, 242: 524, 467: 72, 582: 182, 643: 475, 1068: 26, 1291: 333, 1367: 638 m³/s, contro 10.76 m³/s al volo. Il nodo 643 sta su un ramo del 582 ma ha una portata bankfull più che doppia; il 1068 e il 1367 sono in serie sullo stesso asse, con 26 e 638 m³/s. (Nel run del 18/11 sera: 15: 186, 106: 149, 205: 306, 244: 549, 469: 72, 584: 214, 645: 476, 1070: 23, 1293: 264, 1369: 1118 m³/s.)

*Domanda.* Conviene imporre una sola portata formativa all'ingresso della rete e ripartirla con $\psi$ a ogni nodo, così che la portata bankfull sia coerente lungo la rete? Oppure si accettano valori locali, dichiarando che ogni nodo è trattato come isolato? Se si impone una portata unica, con quale criterio sceglierla alla stazione di San Benigno?

**7. Volo 2019 e DTM corretto del 2019 nel paper.**

*Contesto.* Il lavoro usa il LiDAR 2025 (volo del 17/03/2025). Esiste anche un DTM del 2019 con la batimetria già corretta da altri autori. La correzione dovrebbe essere basata sulla stessa teoria del modulo idraulico (moto uniforme), ma i dettagli non sono ancora documentati: portata al volo, scabrezza, sezioni, ripartizione ai nodi, validazione. L'idea è usarlo solo per un breve paragrafo qualitativo: evoluzione dell'alveo tra il 2019 e il 2025 e dimostrazione delle potenzialità del metodo applicato a più anni. Non sarebbe una baseline.

*Domanda.* Il volo 2019 e il suo DTM corretto entrano nel paper? Se sì, come:
- (a) Solo il paragrafo qualitativo, con il DoD 2025 − 2019 e i limiti dichiarati (correzioni fatte da autori diversi).
- (b) Nessun confronto in questo paper: il multi-temporale resta uno sviluppo futuro, citato nelle conclusioni.

Se (a): chi può fornire i dettagli della correzione 2019?

## Domande con risposta

**10. Rivista e struttura del paper.**

*Contesto: la rivista.* Il 02/12/2026 abbiamo confrontato cinque riviste sui loro siti (dettagli nel Quadro generale della Scaletta). Proposta: *Water Resources Research* come prima scelta, perché pubblica metodi di stima della batimetria su base idraulica (Legleiter, 2015; Schaperow et al., 2019; Neal et al., 2021); open access, APC 3,240 $, nessun costo per la lunghezza. Seconda scelta *JGR: Earth Surface*, lo stesso filone di Ragno et al. (2023): rivista ibrida, 1,000 $ di tariffa base più 125 $ per ogni publication unit oltre 25; il rischio è che si aspetti un risultato morfodinamico, mentre il modulo morfodinamico non migliora quello idraulico. Alternative: *Earth Surface Dynamics*, *Earth Surface Processes and Landforms*, *Geomorphology*. Il corpo del testo è lo stesso per tutte: si scrive nel formato AGU (Key Points, abstract sotto 250 parole, Plain Language Summary, sezione Open Research, circa 25 publication units). Deciso da Elisa il 02/12/2026: corresponding author di ateneo (Elisa o Carlo), dati e release di `Final/` su Zenodo, esperimento 2D tra gli sviluppi futuri, Study Area e Data in una sola sezione.

*Contesto: il modello di Ragno et al. (2023).* Elisa propone di seguire la struttura di Ragno et al. (2023), perché la metodologia è simile. Quel lavoro ha: Key Points, Abstract e Plain Language Summary; un'Introduction che chiude con domande esplicite; la formulazione del problema con lo schema del nodo e il sistema di equazioni; analisi lineare e configurazioni di equilibrio; una Discussion per temi; Conclusions in un elenco numerato; un'appendice, la lista dei simboli, il codice su Zenodo e il Supporting Information. È però un lavoro solo teorico: non ha sito, dati né validazione. La proposta prende da lì le domande esplicite, la formulazione con schema e sistema, la Discussion per temi, le conclusioni numerate, l'appendice con la lista dei simboli e il codice su Zenodo; aggiunge una sezione su sito e dati e una sul disegno della validazione e della sensitività.

*Proposta di scaletta* (nell'ordine confermato il 04/12/2026: fino ad allora la sezione 2 era Study site and data e la 3 il metodo).

- **Parti iniziali.** Titolo; tre Key Points (al massimo 140 caratteri ciascuno); Abstract (sotto 250 parole, con l'RMSE 0.65 → 0.40 → 0.33 m); Plain Language Summary.
- **1. Introduction.** Perché la batimetria conta; cinque gruppi di metodi (ottici e LiDAR batimetrico; velocimetria da immagini; statistici ed euristici; correzione da sezioni rilevate; inversione idraulica); modelli di nodo; gap in tre punti (ripartizione ai nodi, teoria delle biforcazioni usata al contrario, valore della rete non misurato); contributo; domande esplicite.
- **2. Formulation of the method.** Scritta in forma generale: 2.1 Quadro generale e topologia della rete (Figura 1, workflow); 2.2 modulo idraulico (canale singolo, biforcazione, confluenza); 2.3 modulo morfodinamico al nodo: condizioni bankfull, sistema BRT a 6 equazioni, equilibri multipli e regola di scelta, ritorno al volo con ψ (Figura 2, schema del nodo); 2.4 DTM corretto.
- **3. Study site and data.** Il sito come applicazione del metodo: 3.1 L'Orco e il tratto studiato; 3.2 LiDAR e ortofoto del 17/03/2025, maschera bagnata; 3.3 portata a San Benigno (10.76 m³/s); 3.4 rilievi diretti del 07/03/2025 (48 sezioni GNSS, 8 transetti ADCP); 3.5 granulometria; 3.6 applicazione del metodo all'Orco (valori dei parametri e numeri della rete). Tabella 1 (dati), Figura 3 (mappa).
- **4. Validation and sensitivity design.** Stazioni e medie di stazione, metriche, bootstrap delle stazioni, test dei segni; baseline senza rete; piano di sensitività. Tabella 2 (parametri).
- **5. Results.** 5.1 Fondo ricostruito rispetto al DTM grezzo e alla baseline (Figura 4, Tabella 3); 5.2 dove conta la rete: classi descrittive e distanza dal nodo (Figura 5); 5.3 equilibri ai nodi: ψ, nodi asimmetrici, MM − HM, nodi 104 e 582 (Figura 6); 5.4 sensitività (Figura 7).
- **6. Discussion.** 6.1 Interpretazione fisica degli errori (errore medio positivo, pozze, moto uniforme); 6.2 cosa aggiunge la chiusura morfodinamica: coerenza della ripartizione e identificabilità del ramo dominante; 6.3 confronto con la letteratura (Farina et al., 2025; Legleiter, 2015; Neal et al., 2021); 6.4 limiti, trasferibilità, sviluppi futuri (modello 2D; confronto 2019–2025, se non entra nei Results, domanda 7).
- **7. Conclusions.** Elenco numerato, una risposta per ogni domanda dell'Introduction.
- **Parti finali.** Appendice A (riduzione del sistema del nodo); lista dei simboli; Open Research (dati e release di `Final/` su Zenodo, con DOI); Supporting Information (derivazioni complete, tabelle di sensitività e delle stazioni).

Domande esplicite proposte per l'Introduction: (1) quanto si riduce l'errore sul fondo rispetto al DTM grezzo usando solo DTM, maschera bagnata e portata misurata; (2) quanto aggiunge la topologia della rete rispetto a una ricostruzione senza rete; (3) cosa aggiunge la chiusura morfodinamica ai nodi, e dove la teoria non riesce a decidere quale ramo prevale; (4) quanto sono robusti i risultati ai parametri liberi.

*Domanda.*
- *Water Resources Research* o *JGR: Earth Surface*?
- La scaletta va bene? In particolare: il modulo al nodo presentato come uso inverso della teoria BRT, e i risultati al nodo come analisi di cosa la teoria determina (l'asimmetria) e cosa no (il ramo dominante).
- Le quattro domande esplicite vanno bene?

*Risposta di Carlo (04/12/2026, riferita da Elisa).*

- Rivista: *Water Resources Research*.
- Scaletta confermata, con una modifica: il metodo viene prima di sito e dati, perché il sito va presentato solo come applicazione. La proposta sopra è già nel nuovo ordine. I valori usati sull'Orco passano dal metodo alla nuova 3.6 (Application of the method to the Orco); figure: 1 workflow, 2 schema del nodo, 3 mappa del sito, 4–7 Results.
- Per essere allineati alla rivista il paper deve dire in modo esplicito cosa il metodo insegna oltre l'Orco (contributo trasferibile, ruolo della ripartizione ai nodi, cosa la teoria del nodo determina e cosa no, trasferibilità, incertezza, confronto con i metodi pubblicati su WRR, Open Research): elenco completo nel Quadro generale della Scaletta, «Allineamento a Water Resources Research».
- Le quattro domande esplicite: da confermare quando si scrive l'Introduction.

**9. Modifiche al metodo al nodo: da rivedere.**

*Contesto.* Rispetto alla formulazione iniziale (§4.3 del documento di teoria) il trattamento delle biforcazioni nel modulo morfodinamico è cambiato in cinque punti: tirante bankfull della madre limitato dalle sponde e mai sotto il tirante critico; pendenza della madre $S_0$ da una retta sul pelo libero a monte del nodo; tirante per le larghezze dei rami calcolato con $S_0$; sistema del nodo nella forma BRT a 6 equazioni, con pendenza di equilibrio $S_b$ incognita e senza la chiusura $\eta_0=(\eta_1+\eta_2)/2$; ritorno al volo con il fondo dei rami dal moto uniforme (larghezza della maschera, pendenza del tratto) invece che dalla quota $\eta_i$ del nodo. Le domande 2 e 4 riguardano singoli aspetti di queste modifiche.

La §9.1 del documento di teoria ([Modifiche al metodo](TeoriaMetodologica_moduli_idraulico_morfodinamico.md#91-modifiche-al-metodo)) contiene la figura aggiornata del nodo (`fig/nodi_new.png`, da confrontare con `fig/nodi.png` del §4.3) e una tabella che riassume, per ciascuna modifica, la formulazione iniziale, il metodo attuale nel codice e il motivo del cambiamento.

*Domanda.* Le modifiche sono coerenti con l'impostazione del metodo e con BRT / Ragno et al. (2023)? C'è qualcosa che cambieresti prima dell'analisi di sensitività?

*Risposta di Carlo.* Le cinque modifiche sono accettate così come sono, senza cambiamenti prima dell'analisi di sensitività. Il sistema BRT a 6 equazioni con $S_b$ incognita sostituisce correttamente la vecchia chiusura $\eta_0=(\eta_1+\eta_2)/2$, che non conteneva il moto uniforme nei rami. Nel paper vanno dichiarati:

- l'ipotesi BRT di rami di uguale lunghezza che finiscono allo stesso livello: la pendenza di equilibrio $S_b$ (0.57–1.00 $S_0$ nel run di riferimento del 20/11 sera; 0.61–0.99 nel run della §9.2) è diversa dalle pendenze misurate dei rami, che si usano al volo;
- dove il tirante bankfull si ferma a $D_c$ (sponde basse), tirante e larghezza sono misurati a livelli diversi e alla madre il trasporto è alla soglia di moto (legato alla domanda 2);
- al volo il modulo morfodinamico agisce solo tramite $\psi$: il dislivello e la composizione dei rami calcolati a bankfull restano diagnostica. Questo risponde anche alla domanda sul ruolo del trasporto solido alla portata del volo (domanda 5). Nella sensitività conviene guardare se, nei nodi in cui il tirante bankfull non è limitato, le quote $\eta_i$ del nodo resterebbero sotto il pelo libero al volo.

*Verifica fatta (27/11).* Nel run di riferimento il tirante bankfull non è limitato in 2 nodi (104 e 1367): lì le quote $\eta_i$ restano sotto il pelo libero del volo, ma danno tiranti molto diversi tra i due rami (0.13 e 0.79 m al 104, 0.03 e 0.80 m al 1367) contro 0.23–0.44 m del modulo morfodinamico. Le quote sopra il pelo libero si hanno solo nei nodi con tirante limitato (242, 643, 1291; 582 al limite). Il dettaglio è nella §9.1 del documento di teoria.

**5. Ruolo del trasporto solido alla portata del volo.**

*Contesto.* Il trasporto solido entra nel modulo morfodinamico alle condizioni bankfull: al nodo, il sistema BRT (moto uniforme nei rami, bilanci di cella e continuità solida per le classi fine e grossolana) fissa la ripartizione della portata $\psi$, i tiranti e la composizione dei rami. Poi si torna alla portata del volo (10.8 m³/s) per ricostruire il fondo: la portata del volo si ripartisce con la stessa $\psi$ e il tirante di ogni sezione si calcola con il moto uniforme. A questa portata i flussi solidi calcolati sono dell'ordine di 10⁻¹⁶–10⁻²¹ m³/s, cioè nulli, molto sotto la soglia di moto. Il trasporto solido determina quindi il fondo al volo solo attraverso $\psi$; le ripartizioni dei flussi solidi al volo, $\psi_x$, agiscono su quantità nulle.

*Domanda.* È coerente con l'impostazione del metodo (configurazione del nodo formata a bankfull, ritorno al volo solo per la ripartizione della portata)? Va presentato così nel paper?

*Risposta di Carlo (nella risposta alla 9).* Sì: al volo il modulo morfodinamico agisce solo tramite $\psi$, e il dislivello e la composizione dei rami calcolati a bankfull restano diagnostica. Va presentato così nel paper.

**1. Classi delle stazioni GNSS per la validazione.**

*Contesto.* Una delle sotto-domande del paper è dove il modulo morfodinamico migliora quello idraulico: nel canale singolo, a valle delle biforcazioni o a valle delle confluenze. Per rispondere, ognuna delle 48 stazioni GNSS (sezioni trasversali misurate) viene assegnata a un tipo di tratto, ricavato dalla topologia della rete. Con la rete corretta le stazioni sono: 37 nel canale singolo, 5 a valle di una biforcazione, 1 a valle di una confluenza, 5 in altri tratti a canali multipli. Nel canale singolo i due moduli hanno la stessa portata e lo stesso fondo, quindi lo stesso errore per costruzione: il confronto tra i moduli si gioca solo sulle altre 11 stazioni, e con 5, 1 e 5 stazioni per classe gli intervalli di confidenza sono molto larghi (per esempio RMSE 0.09–0.60 m negli altri tratti a canali multipli).

*Domanda.* Come conviene raggruppare le stazioni per il confronto tra i moduli?
- (a) Due classi: canale singolo (37) contro canali multipli (11).
- (b) Nessuna classe: differenza tra i moduli in funzione della distanza dal nodo a monte (11 stazioni).
- (c) Le quattro classi attuali, cioè canale singolo (37 stazioni), a valle di una biforcazione (5), a valle di una confluenza (1), altri tratti a canali multipli (5), riportate solo come descrizione: RMSE ed errore medio per classe, senza intervalli di confidenza né test statistici, perché con 1–5 stazioni non sarebbero significativi.

*Risposta Elisa.* Si combinano le tre opzioni, ognuna con un ruolo diverso.
- Il confronto tra i moduli (differenza di RMSE con intervallo bootstrap delle stazioni, test dei segni) si fa su un solo gruppo: tutte le stazioni nei tratti a canali multipli insieme (11 stazioni GNSS; 15 con ADCP e sottostazioni nel run del 19/11). Nel codice è il gruppo `multi-thread (all types)` di `compare_modules_gnss.m` e `baseline_uniform_depth.m`. Dal 20/11 s015-t30 è nel canale singolo, quindi il gruppo ha 10 stazioni GNSS e 14 con ADCP e sottostazioni (corretto il 01/12/2026). Nel run del 01/12/2026: RMSE HM 0.33 m, MM 0.36 m, differenza MM − HM +2.3 cm [−0.1, +4.1], test dei segni 5 / 9, p = 0.42.
- Nel canale singolo i due moduli coincidono per costruzione: si riporta solo per completezza, e serve per il confronto con il DTM grezzo e con la baseline senza rete.
- Le quattro classi restano solo descrittive (c): RMSE ed errore medio per classe, senza intervalli né test nel testo.
- La differenza tra i moduli in funzione della distanza dal nodo a monte (b) è la figura descrittiva (pannello destro di `GNSS_station_assignment.png`), senza test.

**6. Dati ADCP: copertura dei transetti e peso nella validazione.**

*Contesto: come si fa la validazione.* Il modello ricostruisce in ogni sezione un fondo piatto, cioè una sola quota per tutta la larghezza bagnata, ottenuta come pelo libero meno il tirante medio della sezione. Per confrontarlo con i dati, i punti di ogni sezione misurata (stazione) vengono mediati, e ogni punto è confrontato con la media della sua stazione. Il confronto funziona se la stazione copre la sezione da sponda a sponda: allora la sua media è il fondo medio della sezione, la stessa grandezza che il modello ricostruisce. Le 48 sezioni GNSS rilevate a guado fanno così.

*Contesto: il problema degli ADCP.* Ai dati GNSS si aggiungono 8 transetti ADCP dello stesso giorno (07/03/2025). L'ADCP è stato usato dove non si poteva guadare, quindi i transetti coprono soprattutto la parte profonda della sezione e non arrivano alle sponde, dove il fondo risale. La media di un transetto ADCP è quindi più bassa del fondo medio della sezione: confrontata con il fondo piatto del modello, dà un residuo più alto anche se modello e misure sono corretti.

- Le quote ADCP sono affidabili: nei punti vicini a punti GNSS concordano entro 4–9 cm.
- Nel run del 19/11 il residuo medio delle stazioni ADCP è 0.3–0.6 m più alto di quello delle stazioni GNSS vicine (per esempio tratto 35: a06 +0.74 m contro s022 +0.05 m).
- Con gli ADCP l'errore medio su tutte le stazioni sale da +0.22 a +0.33 m e l'RMSE da 0.30 a 0.40 m: è un effetto della copertura, non dell'accuratezza del modello.

*Contesto: il peso dei punti.* L'ADCP registra un punto ogni 0.1–0.3 m e resta fermo qualche secondo all'inizio dei transetti (49–271 punti per transetto); il GNSS ha un punto ogni 1.5 m circa (mediana 20 punti per stazione). Gli 8 transetti sono il 14% delle stazioni ma il 51% dei punti, e le statistiche (RMSE, errore medio) sono calcolate sui punti: un transetto ADCP pesa quanto 5–6 stazioni GNSS, anche nel bootstrap delle stazioni.

*Domanda.* Come conviene usare gli ADCP nella validazione?
- (a) Tenerli insieme alle sezioni GNSS con la media di stazione, dichiarando l'effetto della copertura.
- (b) Tenerli separati: validazione GNSS per il fondo medio della sezione, e un confronto a parte per gli ADCP (per esempio punto per punto, o solo sulla quota minima del fondo).
- (c) Usarli solo dove completano una sezione GNSS vicina (la parte profonda che non si poteva guadare), per ottenere sezioni complete da sponda a sponda.

E per il peso: diradare i punti ADCP a una spaziatura simile a quella dei GNSS (circa 1.5 m), dare lo stesso peso a ogni stazione nelle statistiche, oppure tenere tutti i punti?

*Risposta Elisa.* Opzione (a): gli ADCP restano nella validazione insieme alle sezioni GNSS, con la media di stazione, come misure dirette di due tipi; nel paper si dichiara l'effetto della copertura. Esclusa la (c). Per il peso: punti ADCP diradati a circa 1.5 m, la spaziatura dei GNSS (`adcp_min_spacing = 1.5` nel config). Il diradamento conserva tutta la lunghezza dei transetti e passa da 1024 a 128 punti (9–25 per transetto): i transetti pesano nelle statistiche più o meno come una sezione GNSS, invece di 5–6. Il valore degli ADCP resta nella copertura: misurano le parti profonde dove non si poteva guadare, con quote che concordano con il GNSS entro 4–9 cm. La densità oltre 1.5 m non aggiunge informazione al confronto, che usa la media di stazione.

*Aggiunta (Elisa, 02/12/2026).* Nessun gruppo solo GNSS: il confronto si fa su tutte le misure dirette, GNSS + ADCP (gruppo `all stations`, 59 stazioni, già negli output di `compare_modules_gnss` e `baseline_uniform_depth`); non si aggiunge un gruppo solo GNSS. Limite da dichiarare: la media di un transetto ADCP non è il fondo medio della sezione (i transetti coprono soprattutto le parti profonde), quindi RMSE ed errore medio su tutte le stazioni comprendono un effetto della copertura. Controllo da citare nel paper: sulle sole 48 sezioni GNSS RMSE 0.30 m ed errore medio +0.22 m, contro 0.33 m e +0.25 m su tutte le stazioni (run del 01/12/2026).

**8. Piano dell'analisi di sensitività: parametri, intervalli e metriche.**

*Contesto.* Il run di riferimento è quello del 20/11 sera: 48 stazioni GNSS, RMSE 0.30 m, errore medio +0.22 m in entrambi i moduli. La proposta è di variare un parametro alla volta attorno ai valori di riferimento, tenendo fissi tutti gli altri, per circa 15 run in tutto. Per ogni run si guardano: RMSE ed errore medio di entrambi i moduli su tutte le stazioni (GNSS e ADCP diradati, domanda 6) e sul gruppo delle stazioni nei tratti a canali multipli (domanda 1); la differenza di RMSE tra modulo morfodinamico e idraulico; la quota di portata $\psi$ ai nodi e il numero di nodi asimmetrici; il P95 della mappa MM − HM.

| Parametro | Riferimento | Valori proposti | Motivo |
| --- | --- | --- | --- |
| $n$ di Manning | 0.030 | 0.025, 0.035, 0.040 | intervallo tipico dei fiumi ghiaiosi; il valore non è calibrato |
| Passo tra le sezioni `dx` | 10 m | 5, 20 m | discretizzazione |
| Soglia dei salti isolati `glitch_tol` | 0.20 m | 0.10, 0.30 m | pre-processing di $z_{DTM}$ |
| Lunghezza delle celle $\alpha$ | 4 | 2, 6 | modello a due celle |
| Larghezza al nodo | bankfull dal DTM | maschera al volo | già provato il 18/11 (§9.3) |
| Finestra della pendenza al nodo `L_node` | 400 m | 200, 800 m | pendenza ai nodi |
| Soglia minima della pendenza al nodo `S_floor_prctile` | 0.05 | 0.10 | comprende il nodo di testa 13 (deciso il 20/11: soglia minima, dichiarata come limite) |
| Regola di scelta della soluzione | più vicina a $\psi_{hyd}$ | alternative della domanda 4 | equilibri multipli |

Restano fissi, perché non sono parametri liberi: $`\theta^*_{BF}/\theta^*_c=1.62`$ e $`\theta^*_c=0.03`$ (valori di letteratura), il coefficiente di Ikeda $r=0.65$ (letteratura) e la portata del volo (10.76 m³/s, portata giornaliera misurata).

*Domanda.* Basta variare un parametro alla volta, oppure servono combinazioni?

*Risposta Elisa.* Per ora la sensitività si fa così: i parametri e i valori della tabella, un parametro alla volta attorno al run di riferimento, senza combinazioni di parametri.

*Aggiunta (Elisa, 02/12/2026).* Il run di riferimento è quello del 01/12/2026. Per la regola di scelta si aggiunge un run con l'altra soluzione asimmetrica ai nodi 104 e 582, dove le due soluzioni sono quasi equidistanti da $\psi_{hyd}$ e le misure indicano l'altra (domanda 4).
