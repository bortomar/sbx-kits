# PostgreSQL sandbox

- A PostgreSQL server runs locally in this sandbox on port 5432. User, password and database are all `db`.
- `psql` connects without arguments (`PG*` variables are set). `DATABASE_URL` is set too and overrides `.env` files.
- The `db` user may create databases (for test databases).
- Manage the server with `sudo pg-sandbox status|start|stop|restart`; the log is in `/var/log/postgresql/postgresql.log`.
