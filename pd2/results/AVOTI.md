# Rezultātu izcelsme

Visi skaitļi iegūti autora eksperimentā 13.12.2026.; COST ir optimizatora aplēse.

- `SYS_PLAN_TABLE.csv` un `Visas_plna_darbbasr_nodaljumu_robeas.csv`: oriģinālie autora CSV eksporti bez izmaiņām.
- `05_plani_pirms.csv` un `08_plani_pec.csv`: no attiecīgajiem oriģinālajiem eksportiem pievienoti kolonnu virsraksti un noņemti precīzi dublikāti. Pirms indeksiem 149 uz 73 rindas; pēc indeksiem 84 uz 77 rindas. 11 plāni katrā posmā.
- `01_tabultelpas.csv`, `02_tabulas.csv`, `03_nodalijumi.csv`, `04_cost_pirms.csv`, `06_indeksi.csv`, `07_cost_pec.csv`: pārrakstīti no autora ekrānattēliem un pabeigtās atskaites; tie nav sākotnējie IntelliJ CSV eksporti. COST vērtības salīdzinātas ar plānu sakņu ierakstiem. `01_tabultelpas.csv` kolonna FILE_NAME atstāta tukša, jo pilnie OMF nosaukumi nav droši atjaunojami; tā nenozīmē NULL datu bāzē. Pārējās tukšās metadatu vērtības atbilst ekrānattēlos redzamajām NULL vērtībām.

SQL plānu COST ir optimizatora novērtējums, nevis izmērīts izpildes laiks. Autora ekrānattēli atrodas mapē `../images/`; plāni pilnā apjomā pieejami CSV.

- `BLOCKS_no_tabulu_staun_tas_pats_rdtjs.csv` un `5__11_plani_mazs_csvarbbas_un_predikti.csv` - autora 64 KB salīdzinājuma oriģinālie CSV, bez izmaiņām. `09_ekstenti.csv` un `11_plani_mazs.csv` - tie paši dati ar kolonnu virsrakstiem (34 un 67 rindas). `10_cost_mazs.csv` - 11 rindu faktiskie rezultāti no ekrānattēla, COST salīdzināts ar plānu sakņu ierakstiem. Kopā 33 plāni un 217 atšķirīgas operāciju rindas.
