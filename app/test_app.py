from app import app


def test_inicio():
    r = app.test_client().get("/")
    assert r.status_code == 200
    assert "version" in r.get_json()


def test_health():
    r = app.test_client().get("/health")
    assert r.get_json() == {"status": "ok"}
