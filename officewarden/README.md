# OfficeWarden remote access engine

This branch is RustDesk 1.5.5 (AGPL-3.0, https://github.com/rustdesk/rustdesk) as used inside OfficeWarden for remote access.

- Every change we make is in `officewarden/brand.sh` (name, icon, our own connection server), applied at build time.
- `.github/workflows/officewarden-windows.yml` builds the Windows x64 engine; other upstream workflows are removed on this branch.
- The licence of this code stays AGPL-3.0 (see LICENCE).
