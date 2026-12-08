#!/bin/sh
# Started as root (the default): make sure /data exists and belongs to PUID:PGID, then run Back in
# Frame as that user, without any privileges. Docker creates a missing host folder as root, so this
# is what lets you skip creating and chown-ing folders yourself. The photo folder is never touched.
# Started with --user / `user:`: nothing to do, run as that user.
set -e
if [ "$(id -u)" = "0" ]; then
    uid="${PUID:-1000}"
    gid="${PGID:-1000}"
    case "$uid$gid" in *[!0-9]*) echo "PUID and PGID must be numbers" >&2; exit 1 ;; esac
    if [ "$uid" = "0" ]; then
        echo "Refusing to run as root; set PUID to an ordinary user (Unraid: 99, PGID 100)" >&2
        exit 1
    fi
    mkdir -p /data
    if [ "$(stat -c %u:%g /data)" != "$uid:$gid" ]; then
        chown -R "$uid:$gid" /data || {
            echo "Cannot give /data to $uid:$gid. Allow the CHOWN, SETUID and SETGID capabilities," >&2
            echo "or chown the data folder on the host and start the container with --user $uid:$gid." >&2
            exit 1
        }
    fi
    exec setpriv --reuid="$uid" --regid="$gid" --clear-groups --inh-caps=-all --bounding-set=-all -- "$@"
fi
exec "$@"
