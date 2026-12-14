# Faktiskie PD4 rezultāti

`image_manifest.json`, `image_identity.txt` un `docker_state.txt` ir autora iesniegtās Docker komandu izvades no Datubaze.zip. Tās saglabātas nemainītas, arī sākotnējā kodējumā. Manifests satur linux/amd64 ierakstu ar Compose fiksēto SHA-256; image_identity.txt apstiprina linux/amd64. docker_state.txt rāda visus trīs konteinerus healthy.

Visi `*_no_ekranattela.csv` un iepriekšējie `*_no_ekranatteliem.csv` ir pārnesumi no autora attēliem, nevis tieši SQL eksporti. Jauno pārnesumu avoti uzskaitīti REZULTATU_AVOTI.csv. Saglabāta rezultātu rindu secība. Q3 vērtība `NULL` nozīmē SQL null, kas IntelliJ redzams kā `<null>`; tas nav datuma teksts datubāzē. Naudas vērtības Word tabulās attēlotas ar divām zīmēm aiz komata, neizmainot skaitlisko vērtību.

Apstiprināts: abi INSERT pa 5 rindām un COMMIT; pilni klienti/pasutijumi dati; Q1-Q3; darba sesija; trīs yb_servers() rindas; tieši divas parastās tabulas shēmā pd4 ar is_colocated=false; klienti trīs tablets ar vienu līderi un diviem sekotājiem katram.

`masters.txt` un `universe_config.json` iesniegtajā arhīvā ir tukši. Tie nav sekmīgas administratīvās izvades pierādījumi. Pasūtījumu tabletu faktiskais repliku izvietojums vēl nav saņemts. Sākuma Universe momentuzņēmumā fiksētās 5 under-replicated tablets nav pārrakstītas uz 0; jaunāks Overview nav saņemts. SQL autentifikācijas kārtulas vēl nav nolasītas.
