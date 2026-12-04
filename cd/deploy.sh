#!/usr/bin/env bash
set -euo pipefail

if [ "${GITHUB_REF:-}" == 'refs/heads/master' ] && [ "${GITHUB_EVENT_NAME:-}" == 'push' ]; then
    mkdir -p cd/deploy
    # delete decrypted keys on exit, even if a step fails
    trap 'rm -rf cd/deploy' EXIT

    openssl aes-256-cbc -pass env:GPG_ENCPHRASE -in cd/pubkeys.asc.enc -out cd/deploy/pubkeys.asc -pbkdf2 -d
    openssl aes-256-cbc -pass env:GPG_ENCPHRASE -in cd/prikeys.asc.enc -out cd/deploy/prikeys.asc -pbkdf2 -d
    gpg --batch --fast-import cd/deploy/pubkeys.asc
    gpg --batch --fast-import cd/deploy/prikeys.asc

    mvn -B deploy -P ossrh --settings cd/mvnsettings.xml
fi
