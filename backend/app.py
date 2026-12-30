import json
import os
import secrets
import sqlite3
from contextlib import closing
from pathlib import Path
from typing import Annotated
from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel, Field
from backend.engine import Record, apply

ROOT = Path(__file__).parent
CONFIG = json.loads((ROOT / 'config.json').read_text())
SEEDS = json.loads((ROOT / 'seed.json').read_text())

class Change(BaseModel):
    value: str = Field(default='', max_length=4096)
    revision: int = Field(ge=0)

class RecordView(BaseModel):
    id: str
    title: str
    subtitle: str
    status: str
    value: int
    detail: str
    revision: int

def create_app(db_path: str | Path, token: str = '') -> FastAPI:
    app = FastAPI(title=CONFIG['name'] + ' API', version='1.0', docs_url=None if token else '/docs', redoc_url=None, openapi_url=None if token else '/openapi.json')
    path = str(db_path)
    with closing(sqlite3.connect(path)) as db:
        db.execute('CREATE TABLE IF NOT EXISTS records (id TEXT PRIMARY KEY, payload TEXT NOT NULL, revision INTEGER NOT NULL DEFAULT 0)')
        db.executemany('INSERT OR IGNORE INTO records (id,payload) VALUES (?,?)',
                       [(row['id'], json.dumps(row)) for row in SEEDS])
        db.commit()

    def authorize(authorization: str | None):
        if token and not secrets.compare_digest((authorization or '').encode(), ('Bearer ' + token).encode()):
            raise HTTPException(401, 'Unauthorized')

    @app.get('/health')
    def health():
        return {'status': 'ok'}

    @app.get('/v1/records', response_model=list[RecordView])
    def records(authorization: Annotated[str | None, Header()] = None):
        authorize(authorization)
        with closing(sqlite3.connect(path)) as db:
            return [dict(json.loads(payload), revision=revision) for payload, revision in
                    db.execute('SELECT payload,revision FROM records ORDER BY id')]

    @app.post('/v1/records/{record_id}/action', response_model=RecordView)
    def change(record_id: str, change: Change, authorization: Annotated[str | None, Header()] = None):
        authorize(authorization)
        with closing(sqlite3.connect(path)) as db:
            db.execute('BEGIN IMMEDIATE')
            row = db.execute('SELECT payload,revision FROM records WHERE id = ?', (record_id,)).fetchone()
            if row is None:
                raise HTTPException(404, 'Record not found')
            payload, revision = row
            if revision != change.revision:
                raise HTTPException(409, 'Record changed. Refresh and retry.')
            try:
                updated = apply(Record(**json.loads(payload)), CONFIG['actionType'], change.value)
            except ValueError as err:
                raise HTTPException(422, str(err)) from err
            db.execute('UPDATE records SET payload=?, revision=? WHERE id=?', (json.dumps(updated.json()), revision+1, record_id))
            db.commit()
            return dict(updated.json(), revision=revision+1)
    return app

def production_app():
    token = os.getenv('PORTFOLIO_ACCESS_TOKEN', '')
    if len(token) < 32:
        raise RuntimeError('Set PORTFOLIO_ACCESS_TOKEN to a private random value of at least 32 characters.')
    return create_app(os.getenv('PORTFOLIO_DB', '/tmp/portfolio.sqlite'), token)

def demo_app():
    return create_app(os.getenv('PORTFOLIO_DB', '/tmp/portfolio-demo.sqlite'))
