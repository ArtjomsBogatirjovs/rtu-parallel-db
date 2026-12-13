# 1. praktiskais darbs — Datu bāzes metadatu izmantošana

Darbs izpildīts 13.12.2026. Oracle AI Database 26ai Free Release 23.26.3.0.0; SQL klients IntelliJ IDEA Ultimate.

## Datubāzes palaišana

Esošai videi atver Docker Desktop un PowerShell izpilda `docker start oracle-pd1`. Jaunai videi šajā mapē izveido `.env` no `.env.example`, norāda savu paroli un izpilda `docker compose up -d`. Turpina pēc datubāzes gatavības (`healthy`). Esošo datu sējumu nedzēš.

| Savienojums | Lietotājs | Service | Autentifikācija |
|---|---|---|---|
| `PD1_SYS_ROOT` | `SYS` | `FREE` | SYSDBA |
| `PD1_SYS_PDB` | `SYS` | `FREEPDB1` | SYSDBA |
| `PD1` | `PD1` | `FREEPDB1` | User & Password |

Visiem: `127.0.0.1:1521` (vai `.env` iestatītais ports). Darba shēma `PD1`, Tx: Manual. Paroli skriptā `03_schema_setup.sql` aizvieto tikai lokālajā konsolē. Paroles un `.env` nepievieno Git.

## Skriptu secība jaunai datubāzei

| Skripti (`scripts/`) | Savienojums |
|---|---|
| `01_instance_baseline.sql`, `02_memory_buffers.sql` | `PD1_SYS_ROOT` |
| `03_schema_setup.sql` | `PD1_SYS_PDB` |
| `04_heap_tables.sql`, `05_iot_table.sql` | `PD1` (izveido savienojumu pēc 03. skripta) |
| `06_compact_permissions.sql` | `PD1_SYS_PDB` |
| `07_compact_prepare.sql`, `08_compact_metadata.sql` | `PD1` |
| `09_compact_tablespace.sql` | `PD1_SYS_PDB` |
| `10_compact_compare.sql` | `PD1` |
| `11_compact_cache.sql` | `PD1_SYS_ROOT` |

08. skripta B blokam ieslēdz DBMS_OUTPUT. 10. skriptā izpilda C1, P1, C2, P2, C3, P3, C4 un M7 secīgi. Izveides un datu ievades komandas jau sagatavotā datubāzē atkārtoti neizpilda.

## Darba rezultāti

Izpildīti visi pieci uzdevuma punkti: vadības instance un atmiņas buferi, kaudzes tabulas, IOT, divu tabulu heš-klasteris, indeksi un krātuves metadati, salīdzināšana, trīs faktiskie izpildes plāni un secinājumi. C1–C4 atgrieza 50 pasūtījumus un summu 25874,50. Rezultāti un analīze iekļauti atskaitē `ArtjomsBogatirjovs171RDB112_1pd.docx`. Bloku izmantošanas izvade saglabāta `results/B_bloku_izmantosana.csv`; ekrānattēli - `images/`.
