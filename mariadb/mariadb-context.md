# MariaDB sandbox

- A MariaDB server runs locally in this sandbox on port 3306. User, password and database are all `db`.
- `mariadb` connects without arguments (credentials are in `~/.my.cnf`). `DATABASE_URL` is set too and overrides `.env` files.
- The `db` user may create databases named `db_*` (for test databases).
- The server may still be starting right after sandbox start. On a connection error check `sudo mariadb-sandbox status`.
- Manage the server with `sudo mariadb-sandbox status|start|stop|restart`; the log is in `/var/log/mariadb/error.log`.
