import os

import requests

BASE = os.environ.get("QA_BASE_URL", "http://localhost:8080").rstrip("/")
ENV = os.environ.get("QA_ENV", "")


def test_health():
    assert requests.get(f"{BASE}/health", timeout=5).text.strip() == "ok"


def test_ready():
    assert requests.get(f"{BASE}/ready", timeout=5).json()["ready"] is True


def test_it_is_the_environment_it_says():
    if ENV:
        assert requests.get(f"{BASE}/ready", timeout=5).json()["env"] == ENV


def test_visits_counts_up_in_postgres():
    first = requests.get(f"{BASE}/visits", timeout=5).json()
    second = requests.get(f"{BASE}/visits", timeout=5).json()
    assert second["store"] == "postgres"
    assert second["visits"] > first["visits"]


def test_two_copies_answer():
    names = {
        requests.get(f"{BASE}/whoami", headers={"Connection": "close"}, timeout=5).json()["instance"]
        for _ in range(10)
    }
    assert len(names) >= 2


def test_cats_carry_the_greeting():
    body = requests.get(f"{BASE}/cats", timeout=5).json()
    assert body["greeting"]
    assert body["cats"]


def test_unknown_route_is_404():
    assert requests.get(f"{BASE}/nope", timeout=5).status_code == 404
