# DDEV sandbox

- DDEV is installed (`ddev --version`) and uses the Docker engine inside this sandbox.
- Use `ddev config`, `ddev start`, `ddev describe`, `ddev stop` in the project directory.
- The database server runs inside DDEV containers, not on this machine.
  Prefer `ddev mysql` or `ddev describe` to get connection details.
- `mariadb-client` is installed locally (`mariadb`, `mariadb-dump`) for connecting to the DDEV database
  from outside the containers, using the host port shown by `ddev describe`.
- Network egress is restricted. If an image pull or download fails, the host user must allow the domain
  (`sbx policy log` shows blocked requests).
