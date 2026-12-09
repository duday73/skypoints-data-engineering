-- One row per redemption event; array expansion preserves feed-level member_id/feed_date.
INSERT INTO CURATED.REDEMPTION_TRANSACTION
 (MEMBER_ID,FEED_DATE,TXN_ID,TXN_DATE,PARTNER,MILES_REDEEMED,STATUS,SOURCE_FILE,BATCH_ID,INGESTED_AT)
SELECT p.PAYLOAD:member_id::VARCHAR,
       TRY_TO_DATE(p.PAYLOAD:feed_date::VARCHAR,'YYYYMMDD'),
       r.value:txn_id::VARCHAR,
       TRY_TO_DATE(r.value:txn_date::VARCHAR,'YYYYMMDD'),
       r.value:partner::VARCHAR,
       TRY_TO_NUMBER(r.value:miles_redeemed::VARCHAR),
       UPPER(r.value:status::VARCHAR),p.SOURCE_FILE,p.BATCH_ID,p.INGESTED_AT
FROM RAW.REDEMPTION_LANDING p,
     LATERAL FLATTEN(INPUT=>p.PAYLOAD:redemptions) r
WHERE r.value:txn_id IS NOT NULL;

-- Profile enrichment example: join by stable member ID, not display name.
SELECT x.*, m.MEMBER_NAME, m.COUNTRY, m.TIER_CODE
FROM CURATED.REDEMPTION_TRANSACTION x
LEFT JOIN STG.MEMBER_LATEST m ON m.MEMBER_ID=x.MEMBER_ID;
