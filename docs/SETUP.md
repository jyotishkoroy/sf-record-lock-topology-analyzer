# Setup & Deployment

## Deploy
```bash
sf org login web --set-default --alias LockAnalyzer
sf project deploy start --source-dir force-app
sf org assign permset --name LockTopologyAnalyzer_Admin
```

## Open
App Launcher → **Lock Topology Analyzer** → Tab **Lock Topology Analyzer**

## Notes
- No custom objects
- No callouts
- Async scan reads `AsyncApexJob` failures; use Manual Analysis for synchronous cases.
