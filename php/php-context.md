# PHP sandbox

- PHP (`php`, from packages.sury.org) and Composer 2 (`composer`) are installed. Run them directly.
- Check the version with `php -v` and the loaded extensions with `php -m`.
- Another extension can be added with `sudo apt-get install phpX.Y-<name>`; to keep it, add it to the kit's `extensions` argument.
- This kit ships no database server.
- Network egress is restricted. If a download fails, `sbx policy log` (run by the host user) shows the blocked domain.
