#!/bin/bash
set -euo pipefail

echo "=== [1/3] Installing Salesforce CLI ==="
# v2.132.14 is the last version confirmed working with Node.js v18 + Modeler Plugin
npm install @salesforce/cli@2.132.14 --global
sf version

echo "=== [2/3] Installing Modeler Plugin ==="
# pipe 'y' to accept the unsigned plugin prompt
# v260.1024.0 is the last version compatible with Node.js v18
(yes || true) | sf plugins install @ind-rcg/modeler-sfdx-cli-plugin@260.1024.0
sf plugins | grep modeler

echo "=== [3/3] Configuring Consumer Key ==="
CONFIG_PATH="appl/config/config.json"

if [ -n "${SF_CONSUMER_KEY:-}" ]; then
    if [ -f "$CONFIG_PATH" ]; then
        python3 - <<PYEOF
import json, os
path = os.environ['CONFIG_PATH']
key  = os.environ['SF_CONSUMER_KEY']
with open(path) as f:
    cfg = json.load(f)
cfg['sfConsumerKey'] = key
with open(path, 'w') as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
print(f"sfConsumerKey configured in {path}")
PYEOF
    else
        echo "config.json not found yet — configure sfConsumerKey manually after setting up the workspace."
        echo "  Path: ${CONFIG_PATH}"
    fi
else
    echo "SF_CONSUMER_KEY secret is not set."
    echo "After setting it in Codespace Secrets, rebuild the container, or edit manually:"
    echo "  ${CONFIG_PATH}  ->  \"sfConsumerKey\": \"<your consumer key>\""
fi

echo ""
echo "=== Setup complete ==="
echo ""
echo "Remaining manual steps:"
echo "  1. Run: sf modeler workspace create"
echo "  2. Download the Modeler Package from your Salesforce org"
echo "     (Lightning App Builder > CG Cloud Modeler Packages component)"
echo "  3. Extract the package and copy files into src/"
echo "  4. Verify sfConsumerKey in ${CONFIG_PATH}"
echo "  5. Build and start simulator:"
echo "       sf modeler workspace cleanup"
echo "       sf modeler workspace build"
echo "       sf modeler workspace server start"
