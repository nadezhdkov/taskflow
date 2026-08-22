#!/bin/sh
set -e

# Aplica migrações pendentes a cada deploy — importante no Easypanel, onde
# não dá pra rodar `alembic upgrade head` manualmente com facilidade a cada
# push.
uv run alembic upgrade head

exec uv run fastapi run app/main.py --host 0.0.0.0 --port 8000
