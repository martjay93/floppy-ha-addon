#!/bin/sh
set -eu

# Home Assistant persists /data across restarts and add-on upgrades.
# Keep Floppy's app data, backups, PostgreSQL and Valkey there.
mkdir -p /data/db /data/backups /data/pgdata /data/valkey
mkdir -p /floppy

link_persistent_dir() {
    target="$1"
    link="$2"

    # The upstream bundled Dockerfile pre-creates empty pgdata/valkey
    # directories. Replace only empty real directories, never existing data.
    if [ -e "$link" ] && [ ! -L "$link" ]; then
        rmdir "$link" || {
            echo "Refusing to replace non-empty directory: $link" >&2
            exit 1
        }
    fi
    ln -sfn "$target" "$link"
}

link_persistent_dir /data/db /floppy/db
link_persistent_dir /data/backups /floppy/backups
link_persistent_dir /data/pgdata /floppy/pgdata
link_persistent_dir /data/valkey /floppy/valkey

export FLOPPY_DATA_DIR=/floppy/db
export BACKUP_DIR=/floppy/backups
export TZ=Europe/Stockholm
# The bundled image normally insists PGDATA itself is a Docker mountpoint.
# HA persists the parent /data volume instead, so the symlink target is still
# durable across restarts/upgrades; bypass only that mountpoint-path check.
export FLOPPY_BUNDLED_ALLOW_EPHEMERAL=true

# The add-on options are read at every start. Keep credentials out of logs.
if [ -f /data/options.json ]; then
    REGISTRATION="$(jq -r '.registration // true' /data/options.json)"
    TMDB_API="$(jq -r '.tmdb_api // empty' /data/options.json)"
    case "$REGISTRATION" in
        true)  export REGISTRATION=True ;;
        false) export REGISTRATION=False ;;
        *) echo "Invalid registration option: $REGISTRATION" >&2; exit 1 ;;
    esac
    if [ -n "$TMDB_API" ]; then
        export TMDB_API
    fi
fi

export DEMO_ACCOUNT_ENABLED=False

exec /runtime-entrypoint.sh
