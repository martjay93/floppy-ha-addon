# Floppy Home Assistant add-on

![Floppy add-on logo](logo.png)

The logo and app icon are the official Floppy assets from the
[upstream repository](https://github.com/dannyvfilms/Floppy/tree/latest/src/static/img).

This add-on wraps the upstream Floppy **bundled** container image. The bundled
image runs Floppy, PostgreSQL and Valkey in one container; the wrapper places
all persistent state under Home Assistant's `/data` volume.

## Important status

This is an initial community add-on scaffold, not an upstream-supported Floppy
or Home Assistant project. It has not yet been built or smoke-tested on a
Raspberry Pi. Upstream says its bundled image has been cross-built for ARM64,
but not tested on real ARM hardware. Check that the tag has an ARM64 manifest
and expect to verify startup, persistence, and performance on your Pi.

## Install

1. Put this repository on GitHub. Keep `repository.yaml` at the repository root
   and the add-on files inside the `floppy/` folder.
2. Confirm `repository.yaml` points to the GitHub repository where you pushed
   these files.
3. In Home Assistant, open **Settings → Apps → App store → ⋮ → Repositories**.
4. Add your repository URL, then refresh the store.
5. Find **Floppy**, install it, and start it.
6. Open the web UI from the add-on page, or visit `http://HOME_ASSISTANT_IP:8000`.

## First start

- Leave `registration` enabled for the first account you create.
- Create your Floppy account.
- Return to the add-on Configuration tab and turn `registration` off.
- Save and restart the add-on to prevent new account sign-ups.
- Add a TMDB API key if you want movie and TV metadata/artwork.

## Persistent data

Home Assistant mounts the add-on's persistent volume at `/data`. This wrapper
places PostgreSQL under `/data/pgdata` and sets
`FLOPPY_BUNDLED_ALLOW_EPHEMERAL=true` so the bundled image accepts that layout.
Upstream documents this bypass for throwaway tests; this add-on relies on the
fact that `/data` itself persists across add-on restarts and upgrades. Because
this layout has not yet been smoke-tested on Home Assistant OS, verify that
database files remain in `/data/pgdata` after a restart and keep backups before
upgrading the image.

Persistent paths below `/data`:

- `db/` — Floppy's generated signing key and application logs/data directory.
- `backups/` — Floppy's scheduled database snapshots and CSV exports.
- `pgdata/` — bundled PostgreSQL database.
- `valkey/` — bundled Valkey state.

Do not delete the add-on's data when upgrading. Back up the Home Assistant add-on data
before making major upgrades.

## Networking

TCP port 8000 is published on the Home Assistant host. If another service already
uses that port, change `ports` in `config.yaml` and the web UI port token together.

## Updating

The current Dockerfile follows the upstream mutable `latest-bundled` tag. To roll
out an upstream update, bump this add-on's `version` in `config.yaml` and rebuild/
update the add-on image. For a more reproducible release, pin the upstream image to
a tested version tag once the ARM64 image has been verified.

## Troubleshooting

- **Image pull / no matching manifest:** the upstream bundled tag may not include
  ARM64. Check the image manifest before proceeding.
- **Web page does not load:** inspect the add-on log and confirm TCP 8000 is not
  already in use.
- **Data resets:** confirm the add-on was not uninstalled with its data removed.
