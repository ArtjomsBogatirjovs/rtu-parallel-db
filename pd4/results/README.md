# Darba rezultāti

## Sākotnējās komandu izvades

`image_manifest.json`, `image_identity.txt`, `docker_state.txt`, `masters.txt`, `universe_config.json`, `klienti_tablets.txt` un `pasutijumi_tablets.txt` ir sākotnējās komandu izvades. Tās saglabātas nemainītas, arī sākotnējā kodējumā.

Attēla manifests un identitāte dokumentē izmantoto Linux/amd64 attēlu. `docker_state.txt` uzrāda trīs healthy konteinerus; `universe_config.json` - RF=3; abu tabulu saraksti - sešas lietotāja tablets un 18 replikas. `masters.txt` uzrāda trīs ALIVE Master procesus un vienu līderi.

## No ekrānattēliem pārnestie dati

`*_no_ekranattela.csv` un `*_no_ekranatteliem.csv` satur no ekrānattēliem pārnestās vērtības. Tie nav tiešie SQL eksporti. Avoti apkopoti `REZULTATU_AVOTI.csv`; Q3 `NULL` apzīmē SQL null vērtību.

Tabulās ir 5 klienti un 5 pasūtījumi. Q1 atgriež 5 rindas, Q2 un Q3 - pa 3 rindām. Apmaksātā summa ir 550 EUR; visu pasūtījumu summa ir 700 EUR.

`klasteris_no_ekranattela.csv` atspoguļo sākotnējo klastera novērojumu, savukārt `klastera_gala_stavoklis_no_ekranattela.csv` - gala stāvokli ar 0 under-replicated un 0 unavailable tablets. Šie ir atšķirīgu laika momentu dati. Lietotāja tablets un to replikas nošķirtas no sistēmas tablets; līderu un sekotāju lomas atbilst konkrētajam momentuzņēmumam.

Word pamatdaļā ir abu tabulu dati un trīs biznesa vaicājumu rezultāti. B pielikumā apkopotas klastera un YSQL metadatu izvades un to nozīme; C pielikumā - izpildes ekrānattēli. Pilnās sākotnējās izvades šajā katalogā saglabātas bez pārformatēšanas.
