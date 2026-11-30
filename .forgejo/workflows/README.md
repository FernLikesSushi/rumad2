This directory must exist on Codeberg even with no workflows in it: when
`.forgejo/workflows/` is missing, Forgejo Actions falls back to running
`.github/workflows/` itself. CI builds run on GitHub (see
`.github/workflows/flutter-packaging.yml`), not here.
