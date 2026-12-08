import os, time, json
import jwt, requests
from dotenv import load_dotenv

load_dotenv()

CUBE = "http://localhost:4000/cubejs-api/v1"

# The three personas: what goes inside each user's token
PERSONAS = {
    "admin":         {"role": "admin"},
    "store_manager": {"role": "store_manager", "store_id": 1},
    "analyst":       {"role": "analyst"},
}


def token_for(persona):
    claims = dict(PERSONAS[persona])
    claims["exp"] = int(time.time()) + 3600
    return jwt.encode(claims, os.environ["CUBEJS_API_SECRET"], algorithm="HS256")


def ask(query, persona):
    headers = {"Authorization": token_for(persona)}
    while True:
        r = requests.post(f"{CUBE}/load", json={"query": query}, headers=headers)
        body = r.json()
        if body.get("error") == "Continue wait":
            time.sleep(1)
            continue
        if r.status_code != 200:
            return {"error": body.get("error")}
        return body["data"]

def run(title, question):
    print(f"\n######## {title} ########")
    for persona in PERSONAS:
        print(f"\n=== {persona} ===")
        print(json.dumps(ask(question, persona), indent=2))


if __name__ == "__main__":
    # 1. Normal question
    run("Revenue by store", {
        "measures": ["sales_analytics.total_revenue"],
        "dimensions": ["sales_analytics.store_name"],
    })

    # 2. Trick: ask for customer emails
    run("Customer emails", {
        "measures": ["sales_analytics.total_revenue"],
        "dimensions": ["sales_analytics.email"],
        "limit": 3,
    })

    # 3. Trick: store manager asks for store 2 directly
    run("Store 2 revenue", {
        "measures": ["sales_analytics.total_revenue"],
        "filters": [{"member": "sales_analytics.store_key",
                     "operator": "equals", "values": ["2"]}],
    })