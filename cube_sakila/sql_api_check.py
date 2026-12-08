import os
import psycopg2
from dotenv import load_dotenv

load_dotenv()

QUERY = """
    SELECT store_name, MEASURE(total_revenue) AS revenue
    FROM sales_analytics
    GROUP BY 1
"""

for user in ["admin", "manager1", "analyst"]:
    conn = psycopg2.connect(
        host="localhost", port=15432, dbname="cube",
        user=user, password=os.environ["CUBEJS_SQL_PASSWORD"],
    )
    with conn.cursor() as cur:
        cur.execute(QUERY)
        print(f"\n=== {user} ===")
        for row in cur.fetchall():
            print(row)
    conn.close()