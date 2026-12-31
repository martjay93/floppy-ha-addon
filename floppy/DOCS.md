# Floppy add-on notes

Floppy's web interface is exposed on TCP port 8000.

On first boot, wait for migrations and the bundled PostgreSQL/Valkey services to
finish starting. The first boot can take several minutes on a Raspberry Pi.

Create the first account while `registration` is enabled. Disable registration
afterwards from the add-on configuration and restart.

The TMDB API key is optional but recommended for movie and TV metadata.

All state is stored in the add-on's persistent `/data` directory. Back up the
add-on data before changing image versions.
