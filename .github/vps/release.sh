#!/bin/bash
set -euo pipefail
IFS= read -r sha
[[ "$sha" =~ ^[0-9a-f]{40}$ ]] || exit 2
cd /home/ubuntu/grizzly-deploy
exec /usr/bin/env -i HOME=/home/ubuntu USER=ubuntu PATH=/usr/local/bin:/usr/bin:/bin GIT_TERMINAL_PROMPT=0 /bin/bash ./deploy.sh "$sha"
