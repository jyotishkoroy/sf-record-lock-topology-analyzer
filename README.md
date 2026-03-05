# Record Lock Topology Analyzer (Salesforce)

_Deadlock/Contention Predictor for Salesforce record locks_

This is an admin-friendly Salesforce app that helps you **detect and reason about lock contention topology** by:
- scanning **`AsyncApexJob` failures** for lock-related errors (e.g., `UNABLE_TO_LOCK_ROW`)
- reconstructing a **lineage graph** for chained async work (Batch / Queueable / Future)
- building a **contention topology** view (jobs ↔ locked records / object types)
- generating **ordering + isolation recommendations** to reduce lock storms

✅ Works in any Salesforce org (no paid add-ons required)  
✅ No custom objects (only metadata: LWC, Apex, Custom Permission, Permission Set)  
✅ Designed for System Admin / Release Engineering workflows

**Author / Maintainer:** Jyotishko Roy — https://orcid.org/0009-0000-2837-4731  
**License:** Apache-2.0 (see `LICENSE`, `NOTICE`)

---

## What this app can (and can’t) do

**It can**
- identify the objects and record IDs implicated in async lock failures
- surface hotspots (same record repeatedly locked by different job chains)
- show async chain topology (parent → child jobs)
- provide heuristic recommendations: ordering strategies, isolation points, serialization options

**It can’t**
- see synchronous lock failures that never create an `AsyncApexJob`
- infer your exact trigger/flow behavior without org-specific instrumentation

To cover synchronous scenarios, the UI includes a **Manual Analysis** mode where you can paste lock error lines (or record IDs).

---

## Quick start (5 minutes)

1. Install Salesforce CLI (`sf`)  
   See: `docs/SETUP.md`

2. Clone and deploy:
```bash
git clone https://github.com/<you>/sf-record-lock-topology-analyzer.git
cd sf-record-lock-topology-analyzer
sf org login web --set-default --alias LockAnalyzer
sf project deploy start --source-dir force-app
```

3. Assign permission set:
```bash
sf org assign permset --name LockTopologyAnalyzer_Admin
```

4. Open the app:
- App Launcher → **Lock Topology Analyzer**
- Tab → **Lock Topology Analyzer**

---

## Security & privacy

- Reads only from Salesforce standard objects (primarily `AsyncApexJob`).
- No callouts. No external services.

See `SECURITY.md`.

---

## Citation

If you use this in a publication or internal methodology document, please cite via `CITATION.cff`.
