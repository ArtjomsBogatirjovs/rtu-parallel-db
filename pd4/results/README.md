# Faktiskie PD4 rezultāti

`image_manifest.json`, `image_identity.txt`, `docker_state.txt`, `masters.txt`, `universe_config.json`, `klienti_tablets.txt` un `pasutijumi_tablets.txt` ir autora oriģinālās komandu izvades, iesniegtas arhīvā `pd4.zip`. Saglabātas nemainītas, arī sākotnējā kodējumā. Manifests un attēla identitāte apstiprina Compose fiksēto linux/amd64 attēlu. `docker_state.txt` uzrāda trīs healthy konteinerus; `universe_config.json` apstiprina RF=3, bet tablet saraksti - sešas lietotāja Raft grupas un 18 replikas. `masters.txt` uzrāda trīs ALIVE Master procesus un vienu līderi.

Visi `*_no_ekranattela.csv` un `*_no_ekranatteliem.csv` ir pārnesumi no autora ekrānattēliem, nevis tiešie SQL eksporti. Avoti norādīti `REZULTATU_AVOTI.csv` un `REZULTATU_AVOTI_V5.csv`. Q3 `NULL` nozīmē SQL null vērtību. Naudas summu attēlošanas formāts nemaina to skaitlisko vērtību.

Faktiskie rezultāti: 5 klienti un 5 pasūtījumi, Q1 - 5 rindas, Q2 un Q3 - pa 3 rindām. Apmaksātā summa 550 EUR; visu pasūtījumu summa 700 EUR. Gala klastera pārskatā 0 under-replicated un 0 unavailable. Lietotāja tablet izvietojums jānošķir no sistēmas tablets. Raft lomas ir konkrētā momentuzņēmuma vērtības.
