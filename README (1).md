# SkyPoints Member & Redemption ETL (Snowflake)

Solution for the Incubyte Data Engineer assessment. This repository implements a batch-oriented Snowflake pattern for member profile files and nested JSON redemption feeds.

## Deliverables mapped to the brief

| Assessment item | Implementation |
|---|---|
| Raw/landing, staging, country targets | `sql/01_database_setup.sql`, `02_ddl.sql` |
| Age and stale-member flag | `sql/03_member_staging.sql` |
| Country split and latest record wins | `sql/04_country_publish.sql` |
| Flatten redemption JSON + member join | `sql/05_redemption_flatten.sql`, `docs/architecture.md` |
| Mandatory/key/format/business validations | `sql/06_data_quality.sql`, `tests/` |
| Scale considerations | `docs/architecture.md` |

## Run in Snowflake

1. Execute `sql/01_database_setup.sql` and `sql/02_ddl.sql`.
2. In Snowsight, upload the **actual source files** to `@SKYPOINTS.RAW.INGEST_STAGE` (or configure an external stage). Keep files immutable and use unique names/batch identifiers.
3. Execute the file-specific `COPY INTO` examples in `sql/02_ddl.sql` only after mapping each actual source header/layout. The assessment describes a pipe-delimited H/D record feed; the provided browser-saved `.html` files are SharePoint viewer pages, not valid source data files.
4. Run `sql/03_member_staging.sql`, then `sql/04_country_publish.sql`.
5. Load the partner JSON feed into `RAW.REDEMPTION_LANDING` (VARIANT), then run `sql/05_redemption_flatten.sql`.
6. Run `sql/06_data_quality.sql` and inspect all returned rows. These queries are diagnostics; the README recommends gating publication on zero critical failures.

> **Do not treat demo/reconstructed rows as original assessment data.** The uploaded `USA.csv.html`, `IND.csv.html`, and `AUS.xlsx.html` files are saved SharePoint HTML wrappers, not the native CSV/XLSX datasets. This repository intentionally does not fabricate their contents.

## Important design assumptions / questions to call out

- `MEMBER_ID` is treated as the stable member identity for movement across countries, despite the spec's metadata marking Member Name as the key and Member ID as not-key. Names are not safe keys. Confirm with the source owner.
- The flat sample has no explicit source update/effective timestamp. Latest wins is deterministic using `INGESTED_AT`, then `ENROLLMENT_DATE`, `SOURCE_FILE`, `FILE_ROW_NUMBER`; if the source can provide `UPDATED_AT`/event sequence, use it as the primary ordering field.
- The sample dates show enrollment/flight as `YYYYMMDD`; DOB sample `03051985` appears `MMDDYYYY`. Confirm DOB format and use one agreed contract. The SQL uses guarded parsing for common formats and surfaces unparseable values.
- The layout metadata includes Post Code, but the sample header/detail does not. Landing/staging preserve it as nullable and COPY mapping should be adapted if it is present.
- The assessment asks for “billions” daily. The included Snowflake batch design is a scalable baseline, not a claim that a single monolithic MERGE is optimal at that scale. See architecture notes for partitioning, micro-batches, stream/task or orchestration, idempotency and clustering.

## Country codes

Target tables are created for `USA`, `IND`, `PHIL`, `CAN`, and `AU`, matching the countries explicitly shown in the assessment sample. Add country-specific targets through controlled deployment, not ad hoc dynamic SQL.

## Tests

`tests/` contains SQL checks for uniqueness, mandatory values, date validity and member-country exclusivity. Run after staging and publication.

## Git history

The assessment requests incremental commits. Suggested commits:
1. `docs: capture requirements and source assumptions`
2. `feat: add raw and curated table DDL`
3. `feat: stage member profiles and derive age/staleness`
4. `feat: publish country targets with deterministic dedupe`
5. `feat: flatten redemption events`
6. `test: add data quality and reconciliation checks`
7. `docs: add scale and operational design`
