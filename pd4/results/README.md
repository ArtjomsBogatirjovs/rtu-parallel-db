# Faktiskie PD4 rezultāti

`image_manifest.json`, `image_identity.txt` un `docker_state.txt` ir autora iesniegtās Docker komandu izvades no Datubaze.zip. Tās saglabātas nemainītas, arī sākotnējā kodējumā. Manifests satur linux/amd64 ierakstu ar Compose fiksēto SHA-256; image_identity.txt apstiprina linux/amd64. docker_state.txt rāda visus trīs konteinerus healthy.

Visi `*_no_ekranattela.csv` un iepriekšējie `*_no_ekranatteliem.csv` ir pārnesumi no autora attēliem, nevis tieši SQL eksporti. Jauno pārnesumu avoti uzskaitīti REZULTATU_AVOTI.csv. Saglabāta rezultātu rindu secība. Q3 vērtība `NULL` nozīmē SQL null, kas IntelliJ redzams kā `<null>`; tas nav datuma teksts datubāzē. Naudas vērtības Word tabulās attēlotas ar divām zīmēm aiz komata, neizmainot skaitlisko vērtību.

Apstiprināts: abi INSERT pa 5 rindām un COMMIT; pilni klienti/pasutijumi dati; Q1-Q3; darba sesija; trīs yb_servers() rindas; tieši divas parastās tabulas shēmā pd4 ar is_colocated=false; klienti trīs tablets ar vienu līderi un diviem sekotājiem katram.

Jaunajā pārbaudē apstiprināti arī pasutijumi trīs tablets, trīs ALIVE Master (yb-pd4-1 LEADER), gala Overview ar RF=3 un 0 under-replicated / unavailable, mezglu UI skaits un HBA faila kārtulas. Šie pārnesumi ir uzskaitīti REZULTATU_AVOTI_V5.csv. P1-P3 apzīmējumus nosaka augoša hash diapazona secība; CSV rindu secība saglabā oriģinālā UI secību P2, P3, P1.

HBA null lauki ir rakstīti kā NULL; netmask/error null nav tukša parole. Master un tablet lomas ir momentuzņēmums, nevis nemainīga garantija. UI 23 tablets un 69 kopijas nav sešas lietotāja tablets / 18 lietotāja replikas: lielākie skaitļi ietver arī iekšējās struktūras.

Jaunās komandas ir redzamas autora ekrānattēlos, bet jaunie oriģinālie masters.txt, universe_config.json, klienti_tablets.txt un pasutijumi_tablets.txt kā faili vēl nav saņemti. Master saturs pārnests atsevišķā masters_no_ekranattela.csv, nevis izlikts par tiešu TXT eksportu. Pilns universe_config.json nav rekonstruēts. Iepriekšējie tukšie masters.txt un universe_config.json netiek iekļauti šajā atjauninājuma arhīvā, lai tie nepārrakstītu autora jaunās vietējās izvades. Avota arhīvi nav mainīti.
