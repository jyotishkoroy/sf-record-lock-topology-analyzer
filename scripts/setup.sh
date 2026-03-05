#!/usr/bin/env bash
set -euo pipefail
sf org login web --set-default --alias LockAnalyzer
sf project deploy start --source-dir force-app
sf org assign permset --name LockTopologyAnalyzer_Admin
echo "Done. Open Salesforce → App Launcher → Lock Topology Analyzer."
