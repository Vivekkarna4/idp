from fastapi import FastAPI
from prometheus_client import Counter, generate_latest, CONTENT_TYPE_LATEST
from fastapi.responses import Response


app = FastAPI(title="Template Python Service")


hits = Counter('http_hits_total', 'Total HTTP hits')


@app.get('/')
def hello():
hits.inc()
return {"msg": "Hello from template python service"}


@app.get('/metrics')
def metrics():
return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
