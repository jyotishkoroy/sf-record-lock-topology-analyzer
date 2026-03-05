$ErrorActionPreference = "Stop"
sf org login web --set-default --alias LockAnalyzer
sf project deploy start --source-dir force-app
sf org assign permset --name LockTopologyAnalyzer_Admin
Write-Host "Done. Open Salesforce → App Launcher → Lock Topology Analyzer."
