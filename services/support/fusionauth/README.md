# FusionAuth

Local auth for the support service. Compose mounts this directory’s Kickstart files into the FusionAuth container on first boot.

## `kickstart/kickstart.json`

`kickstart.json` is FusionAuth’s first-boot setup script.

On a brand-new database, FusionAuth reads that file once and runs the API calls in it to seed the instance. In this repo it creates the Bravo app, API key, roles, and the five local personas so you don’t have to click through the admin UI.

It only runs when FusionAuth is empty (no API keys, users, or tenants yet). After that, changing `kickstart.json` does nothing unless you wipe the volumes with `docker compose down -v` from `services/support` and start again.
