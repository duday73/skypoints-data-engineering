# Assumptions and unresolved contract questions

1. Is `MEMBER_ID` globally unique and stable across country changes? The use case implies yes; metadata says Member Name is key, Member ID is not.
2. What is the authoritative record ordering? No update timestamp or sequence is shown. Arrival time is only a fallback.
3. Confirm DOB format (sample `03051985` suggests MMDDYYYY); enrollment/flight appear YYYYMMDD.
4. Does the actual feed include Post Code? metadata lists it, sample layout omits it.
5. Confirm valid tier codes and active flag values; checks in this repo are examples based on displayed sample values.
6. Confirm redemption transaction uniqueness scope (global txn_id vs partner + txn_id).
