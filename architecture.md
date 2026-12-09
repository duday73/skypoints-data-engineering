# Architecture and operational notes

## Logical flow

Immutable staged files / JSON -> RAW landing (source payload + batch/file/row lineage) -> typed STG -> quality gate -> deduplicated latest member snapshot -> country-specific CURATED tables. JSON is stored as VARIANT, then `LATERAL FLATTEN` yields one redemption event per row.

## Identity and latest-record semantics

Member ID is selected as the durable identity because country movement must track the same person; Member Name is mutable and non-unique. The assessment metadata labels Member Name as key and Member ID as not-key, which conflicts with this use case. State the assumption and request clarification. Prefer source `updated_at`, CDC sequence, or event version as ordering. In its absence, this implementation uses ingestion timestamp then enrollment date and lineage tie-breakers; this is deterministic but cannot prove true business recency if files arrive late.

## Age and stale definition

Age is calculated as completed years (subtract one when birthday has not occurred this year). `STALE_MEMBER` is TRUE only when a valid last flight exists and the elapsed calendar-day difference is strictly greater than 90; it remains NULL when flight date is missing, avoiding treating unknown activity as stale.

## Scale for very large daily feeds

- Use immutable, date/batch-partitioned files, Snowflake stages, COPY with `ON_ERROR` policy and load history; do not row-by-row inserts.
- Separate ingestion, parsing, quality, and publish steps with orchestration, retries, idempotent batch keys, and audit/reconciliation counts.
- Use Snowflake warehouse sizing/auto-suspend, multi-cluster where concurrency needs it, and workload isolation. Avoid unnecessary full-table scans; incrementally process new batches and changed member keys.
- Deduplicate only changed keys, then MERGE; use clustering only after measured pruning benefit (e.g. batch/date or member key), not by default.
- For country publication, use a controlled mapping and generated per-country MERGE statements or dbt models; transactionally remove old-country placement and upsert new placement. Ensure concurrent batches for a member are serialized or keyed by source version.
- For JSON, keep raw VARIANT for replay; flatten incrementally, enforce transaction ID idempotency (partner + txn_id if txn IDs are not globally unique), and reconcile feed-level event counts and miles.
- Monitor rejects, malformed dates, duplicate keys, late-arriving files, row counts, and source-to-target totals. Quarantine invalid rows rather than silently coercing them.

## Join redemption to member profile

Join flattened transactions to the latest member snapshot on `MEMBER_ID` (left join to preserve orphan transactions for investigation). If member IDs are country-scoped rather than globally unique, use `(COUNTRY, MEMBER_ID)` or a source-issued global surrogate; do not join on member name.

## Source contract caveats

The spec has Post Code in the detail metadata but not the displayed H/D layout. DOB sample `03051985` is consistent with MMDDYYYY while enrollment/flight are YYYYMMDD. The sample intermediate view truncates leading zero in DOB. Obtain a formal contract and preserve raw strings until parsed. Avoid interpreting postcode as numeric if leading zeros are meaningful; assessment says INT, but a VARCHAR is often safer operationally.
