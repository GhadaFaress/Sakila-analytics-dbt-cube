import os, time
import jwt, requests
from dotenv import load_dotenv

load_dotenv()

CUBE = "http://localhost:4000/cubejs-api/v1"


def token(claims, expires_in=3600):
    claims = dict(claims, exp=int(time.time()) + expires_in)
    return jwt.encode(claims, os.environ["CUBEJS_API_SECRET"], algorithm="HS256")


ADMIN = token({"role": "admin"})
MANAGER = token({"role": "store_manager", "store_id": 1})
ANALYST = token({"role": "analyst"})


def post(query, tok):
    headers = {"Authorization": tok} if tok else {}
    while True:
        r = requests.post(f"{CUBE}/load", json={"query": query}, headers=headers)
        body = r.json()
        if body.get("error") == "Continue wait":
            time.sleep(1)
            continue
        return r.status_code, body


REVENUE_BY_STORE = {
    "measures": ["sales_analytics.total_revenue"],
    "dimensions": ["sales_analytics.store_key"],
}


def stores_seen(tok):
    status, body = post(REVENUE_BY_STORE, tok)
    assert status == 200, body
    return {int(r["sales_analytics.store_key"]) for r in body["data"]}


# ---------- what each persona SHOULD see ----------
def test_admin_sees_both_stores():
    assert stores_seen(ADMIN) == {1, 2}


def test_manager_sees_only_store_1():
    assert stores_seen(MANAGER) == {1}


def test_analyst_sees_both_stores():
    assert stores_seen(ANALYST) == {1, 2}


def test_admin_can_see_email():
    status, body = post({"dimensions": ["sales_analytics.email"], "limit": 1}, ADMIN)
    assert status == 200, body


# ---------- what they should NOT see ----------
def test_analyst_cannot_see_email():
    status, body = post({"dimensions": ["sales_analytics.email"], "limit": 1}, ANALYST)
    assert status != 200
    assert "hidden member" in body.get("error", "")


def test_manager_asking_for_store_2_gets_nothing():
    query = {
        "measures": ["sales_analytics.total_revenue"],
        "filters": [{"member": "sales_analytics.store_key",
                     "operator": "equals", "values": ["2"]}],
    }
    status, body = post(query, MANAGER)
    assert status == 200, body
    assert body["data"][0]["sales_analytics.total_revenue"] is None


def test_no_token_is_rejected():
    status, body = post(REVENUE_BY_STORE, None)
    assert status == 403, body


def test_expired_token_is_rejected():
    expired = token({"role": "admin"}, expires_in=-60)   # expired a minute ago
    status, body = post(REVENUE_BY_STORE, expired)
    assert status == 403, body


def test_token_without_role_gets_no_access():
    status, body = post(REVENUE_BY_STORE, token({}))
    assert status != 200, body

# ---------- the other three views ----------
def stores_in(view, measure, store_member, tok):
    """Which store numbers come back for this view and this badge."""
    query = {"measures": [f"{view}.{measure}"], "dimensions": [f"{view}.{store_member}"]}
    status, body = post(query, tok)
    assert status == 200, body
    return {int(r[f"{view}.{store_member}"]) for r in body["data"]}


def test_rentals_admin_sees_both_stores():
    assert stores_in("rental_analytics", "rental_count", "store_key", ADMIN) == {1, 2}


def test_rentals_manager_sees_only_store_1():
    assert stores_in("rental_analytics", "rental_count", "store_key", MANAGER) == {1}


def test_inventory_admin_sees_both_stores():
    assert stores_in("inventory_efficiency", "total_copies", "store_key", ADMIN) == {1, 2}


def test_inventory_manager_sees_only_store_1():
    assert stores_in("inventory_efficiency", "total_copies", "store_key", MANAGER) == {1}


def test_loyalty_manager_sees_only_home_store_1_customers():
    assert stores_in("customer_loyalty", "customer_count", "home_store_key", MANAGER) == {1}


def test_loyalty_analyst_cannot_see_email():
    status, body = post({"dimensions": ["customer_loyalty.email"], "limit": 1}, ANALYST)
    assert status != 200
    assert "hidden member" in body.get("error", "")