#!/bin/bash
set -euo pipefail
cd /home/ubuntu/grizzly-deploy
test "$(id -un)" = ubuntu
for file in deploy.sh check.sh check.mjs release.sh; do test -s "$file"; done
grep -q 'exit 42' deploy.sh
grep -q 'NUXT_SERP_API_KEY' deploy.sh
test ! -e /opt/grizzly-runner
if id grizzly-ci >/dev/null 2>&1; then echo 'Account already exists'; exit 1; fi
archive=$(mktemp)
rule=$(mktemp)
trap 'rm -f "$archive" "$rule"' EXIT
curl -fsSL https://github.com/actions/runner/releases/download/v2.339.1/actions-runner-linux-x64-2.339.1.tar.gz -o "$archive"
echo "54f810059f43463d2caf9d57fec2fc04fab8f57fd207c6d77be57ff7f07ba11f  $archive" | sha256sum -c -
echo 'grizzly-ci ALL=(ubuntu) NOPASSWD: NOSETENV: /usr/local/bin/grizzly-release ""' > "$rule"
sudo visudo -cf "$rule"
sudo useradd --system --create-home --home-dir /opt/grizzly-runner --shell /usr/sbin/nologin grizzly-ci
sudo install -D -m 755 release.sh /usr/local/bin/grizzly-release
sudo install -D -m 644 check.mjs /usr/local/lib/grizzly/check.mjs
sed 's|node "$base/check.mjs"|node /usr/local/lib/grizzly/check.mjs|' check.sh | sudo tee /usr/local/lib/grizzly/check.sh >/dev/null
sudo install -m 440 "$rule" /etc/sudoers.d/grizzly-ci
cd /opt
sudo -Hu grizzly-ci tar xzf - -C /opt/grizzly-runner < "$archive"
sudo -Hu grizzly-ci bash -c 'cd /opt/grizzly-runner && ./config.sh --url https://github.com/artemlaktin/landing-barber --name grizzly-vps --labels grizzly-vps --work _work'
sudo bash -c 'cd /opt/grizzly-runner && ./svc.sh install grizzly-ci && ./svc.sh start && ./svc.sh status'
