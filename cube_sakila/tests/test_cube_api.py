import os, time
import pytest
import jwt, pymysql, requests
from dotenv import load_dotenv

load_dotenv()   # reads your .env file

CUBE = "http://localhost:4000/cubejs-api/v1"


def make_token():
    # A token is a small signed message. Cube checks the signature
    # using CUBEJS_API_SECRET, so only holders of the secret can make one.
    claims = {"role": "admin", "exp": int(time.time()) + 3600}   # valid for 1 hour
    return jwt.encode(claims, os.environ["CUBEJS_API_SECRET"], algorithm="HS256")


def ask_cube(query):
    headers = {"Authorization": make_token()}
    while True:
        r = requests.post(f"{CUBE}/load", json={"query": query}, headers=headers)
        body = r.json()
        if body.get("error") == "Continue wait":   # Cube is still working
            time.sleep(1)
            continue
        assert r.status_code == 200, body
        return body["data"]


def ask_sql(query):
    conn = pymysql.connect(
        host="127.0.0.1", user=os.environ["CUBEJS_DB_USER"],
        password=os.environ["CUBEJS_DB_PASS"], database="analytics",
    )
    with conn.cursor() as cur:
        cur.execute(query)
        return cur.fetchall()


def test_total_revenue_matches_sql():
    cube_rows = ask_cube({"measures": ["sales_analytics.total_revenue"]})
    cube_value = float(cube_rows[0]["sales_analytics.total_revenue"])

    sql_value = float(ask_sql("SELECT SUM(amount) FROM fct_payments")[0][0])

    assert cube_value == sql_value

def test_private_cube_cannot_be_queried():
    headers = {"Authorization": make_token()}
    r = requests.post(
        f"{CUBE}/load",
        json={"query": {"measures": ["fct_payments.total_revenue"]}},
        headers=headers,
    )
    body = r.json()
    assert r.status_code != 200, body                         # no data came back
    assert "hidden member" in body.get("error", ""), body     # refused because it's private

def test_revenue_by_category_matches_sql():
    cube_rows = ask_cube({
        "measures": ["sales_analytics.total_revenue"],
        "dimensions": ["sales_analytics.category_name"],
    })
    cube = {r["sales_analytics.category_name"]: float(r["sales_analytics.total_revenue"])
            for r in cube_rows}

    sql_rows = ask_sql("""
        SELECT f.category_name, SUM(p.amount)
        FROM fct_payments p
        LEFT JOIN dim_film f ON p.film_key = f.film_key
        GROUP BY f.category_name
    """)
    sql = {name: float(total) for name, total in sql_rows}

    assert cube == pytest.approx(sql)

def test_late_rate_matches_sql():
    cube_rows = ask_cube({"measures": ["rental_analytics.late_rate"]})
    cube_value = float(cube_rows[0]["rental_analytics.late_rate"])

    sql_value = float(ask_sql("""
        SELECT SUM(return_status = 'Late') / SUM(return_status IN ('On time', 'Late'))
        FROM fct_rentals
    """)[0][0])

    assert cube_value == pytest.approx(sql_value)

def test_rentals_per_copy_by_store_matches_sql():
    cube_rows = ask_cube({
        "measures": ["inventory_efficiency.rentals_per_copy"],
        "dimensions": ["inventory_efficiency.store_name"],
    })
    cube = {r["inventory_efficiency.store_name"]: float(r["inventory_efficiency.rentals_per_copy"])
            for r in cube_rows}

    sql_rows = ask_sql("""
        SELECT store_name, SUM(rentals) / SUM(copies)
        FROM mart_inventory_efficiency
        GROUP BY store_name
    """)
    sql = {name: float(v) for name, v in sql_rows}

    assert cube == pytest.approx(sql)

def test_store_1_july_2005_matches_sql():
    cube_rows = ask_cube({
        "measures": ["sales_analytics.total_revenue"],
        "filters": [
            {"member": "sales_analytics.store_key", "operator": "equals", "values": ["1"]}
        ],
        "timeDimensions": [
            {"dimension": "sales_analytics.full_date",
             "dateRange": ["2005-07-01", "2005-07-31"]}
        ],
    })
    cube_value = float(cube_rows[0]["sales_analytics.total_revenue"])

    sql_value = float(ask_sql("""
        SELECT SUM(p.amount)
        FROM fct_payments p
        JOIN dim_date d ON p.date_key = d.date_key
        WHERE p.store_key = 1
          AND d.full_date BETWEEN '2005-07-01' AND '2005-07-31'
    """)[0][0])

    assert cube_value == pytest.approx(sql_value)