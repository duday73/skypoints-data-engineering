# Test checklist

Run `sql/06_data_quality.sql` and expect zero rows for critical checks after remediation. Add automated assertions in CI/deployment:

- mandatory name/id/enrollment non-null
- latest snapshot unique by member ID
- member belongs to at most one country target
- Age is completed years and never negative
- stale flag strictly uses >90 days and null flight yields null
- flattened event uniqueness by partner/txn_id (confirm transaction-key contract)
- raw-to-stage and JSON-array-to-flat reconciliation counts
- invalid date strings and out-of-domain codes land in quarantine/reject report

The SQL diagnostic queries intentionally return failing records for review; they do not silently discard them.
