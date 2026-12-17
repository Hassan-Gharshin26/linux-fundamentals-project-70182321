#!/usr/bin/env bash
# Build first, replace the old container, then check the new one.
set -u
fail() {
    echo "Deploy: $2" >&2
    exit "$1"
}
if (( $# != 1 )); then
    fail 2 "Usage: $0 VERSION (example: 1.1)"
fi
[[ $1 =~ ^[0-9]+\.[0-9]+$ ]] || fail 2 'Expected digits.digits'
cd "$HOME/portfolio" || fail 2 'Project missing'
[[ -f Dockerfile && -f site/index.html ]] || fail 2 'Missing site or recipe'
[[ -x scripts/healthcheck.sh ]] || fail 2 'Health script not executable'
image="mysite:$1"
name=portfolio
docker build -t "$image" . || fail 3 'Build failed'
all=$(docker ps -a --format '{{.Names}}') || fail 4 'Cannot list containers'
if grep -Fxq "$name" <<< "$all"; then
    docker stop "$name" || fail 4 'Cannot stop old container'
    docker rm "$name" || fail 4 'Cannot remove old container'
fi
docker run -d --name "$name" --restart unless-stopped -p 80:80 "$image" \
    || fail 5 'Cannot start new container'
sleep 2
./scripts/healthcheck.sh || fail 6 'Health check failed; inspect logs'
echo "Deployed $image"
exit 0
