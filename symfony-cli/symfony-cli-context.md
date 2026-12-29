# Symfony CLI sandbox

- Symfony CLI (`symfony`) is installed. No web server runs until you start it, in the project directory:
  `symfony server:start -d --no-tls --allow-all-ip --port=8000`
- The app is then at `http://localhost:8000`; port 8000 is published to the host. Use `--allow-all-ip`, or the host cannot reach it.
- `symfony server:log` shows logs, `symfony server:stop` stops the server.
