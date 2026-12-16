# Maintainer: Frédéric Pierret <frederic.pierret@qubes-os.org>

# Workaround for verifying git tags
# Feature request: https://bugs.gentoo.org/733430
qubes_verify_sources_git() {
    # To override the default Qubes repository path, set QUBES_OVERLAY_DIR in your make.conf
    LOCAL_QUBES_OVERLAY_DIR="${QUBES_OVERLAY_DIR:-/var/db/repos/qubes}"
    # Import Qubes developers keys
    gpg --import "${LOCAL_QUBES_OVERLAY_DIR}/keys/qubes-developers-keys.asc" 2>/dev/null
    # Trust Qubes Master Signing Key
    echo '427F11FD0FAA4B080123F01CDDFA1A3E36879494:6:' | gpg --import-ownertrust

    # Only tags on the checked-out commit count. A release also needs a tag
    # signed under the requested name: the signature covers the name inside
    # the tag object, not the name of the ref pointing to it.
    VALID_TAG_FOUND=0
    for tag in $(git tag --points-at=HEAD); do
        if [ "$1" != HEAD ] && [ "$(git for-each-ref --format='%(tag)' "refs/tags/$tag")" != "$1" ]; then
            continue
        fi
        if git verify-tag --raw "refs/tags/$tag" 2>&1 | grep -q '^\[GNUPG:\] TRUST_\(FULLY\|ULTIMATE\)'; then
            VALID_TAG_FOUND=1
        fi
    done

    if [ "$VALID_TAG_FOUND" -eq 0 ]; then
        die 'Signature verification failed!'
    fi
}
