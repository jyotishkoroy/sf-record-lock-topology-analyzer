# Architecture

## Inputs
- AsyncApexJob failures (Failed/Aborted)
- Lock message parsing: UNABLE_TO_LOCK_ROW, deadlock
- ParentJobId lineage edges (when populated)

## Output
- Hot records / objects
- Topology (job → record, parentJob → childJob)
- Recommendations (heuristic)
