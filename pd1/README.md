# 1. praktiskais darbs - Datu bāzes metadatu izmantošana

**Statuss:** izpildīts.

[Atskaite Word formātā](ArtjomsBogatirjovs171RDB112_1pd.docx) satur darba metodiku, komandas, rezultātus un secinājumus. SQL faili - `scripts/`, dati - `results/`, ekrānattēli un diagrammas - `images/`.

## Datu bāzes vide

Oracle AI Database 26ai Free 23.26.3.0.0; attēls `container-registry.oracle.com/database/free:23.26.3.0-amd64`. Konteiners `oracle-pd1`, datu sējums `oracle-pd1-data`, noklusējuma adrese `127.0.0.1:1521`.

| Savienojums | Lietotājs | Service | Autentifikācija |
|---|---|---|---|
| `PD1_SYS_ROOT` | `SYS` | `FREE` | SYSDBA |
| `PD1_SYS_PDB` | `SYS` | `FREEPDB1` | SYSDBA |
| `PD1` | `PD1` | `FREEPDB1` | User & Password |

SQL klients - IntelliJ IDEA Ultimate, Oracle dialekts. Darba shēma - `PD1`.

## Konteinera palaišana

Komandas paredzētas mapei `pd1/`. Jaunai videi nepieciešams lokāls `.env` pēc `.env.example` ar administratora paroli `ORACLE_PWD`.

Jauna konteinera izveide:

```sh
docker compose up -d
```

Esoša konteinera palaišana:

```sh
docker start oracle-pd1
```

Lietotāja un shēmas tiesību definīcija ir `scripts/03_schema_setup.sql`; `<lokala_parole>` ir lokālās darba lietotāja paroles vietturis. Sagatavotajā vidē shēmas objekti un dati jau pastāv. Datu sējums un lokālās paroles tiek saglabāti ārpus repozitorija.
