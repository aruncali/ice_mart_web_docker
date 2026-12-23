import os
import pymysql
from flask import Flask, jsonify, request, render_template

app = Flask(__name__)

def db():
    return pymysql.connect(
        host=os.getenv("DB_HOST", "localhost"), port=int(os.getenv("DB_PORT", 3306)),
        user=os.getenv("DB_USER", "root"), password=os.getenv("DB_PASSWORD", "1234aaaa"),
        database=os.getenv("DB_NAME", "supplier_db"),
        cursorclass=pymysql.cursors.DictCursor, autocommit=True)

SORTS = {"relevance": "p.id", "low": "p.price ASC", "high": "p.price DESC", "new": "p.created_at DESC"}

@app.route("/")
def home():
    return render_template("index.html")

@app.route("/health")
def health():  # used by Docker / AWS load balancer health checks
    try:
        with db() as c, c.cursor() as cur:
            cur.execute("SELECT 1")
        return jsonify(status="ok")
    except Exception as e:
        return jsonify(status="db_error", detail=str(e)), 500

@app.route("/api/products")
def products():
    a, where, args = request.args, ["1=1"], []
    if a.get("q"):
        where.append("(p.name LIKE %s OR p.flavour LIKE %s)"); args += [f"%{a['q']}%"] * 2
    if a.get("flavour"):
        where.append("p.flavour=%s"); args.append(a["flavour"])
    if a.get("city"):
        where.append("s.city=%s"); args.append(a["city"])
    if a.get("state"):
        where.append("s.state=%s"); args.append(a["state"])
    if a.get("max_price"):
        where.append("p.price<=%s"); args.append(float(a["max_price"]))
    if a.get("veg") == "1":
        where.append("p.veg=1")
    order = SORTS.get(a.get("sort"), "p.id")
    sql = f"""SELECT p.*, s.name AS supplier, s.city, s.state, s.phone
              FROM products p JOIN suppliers s ON s.id=p.supplier_id
              WHERE {' AND '.join(where)} ORDER BY {order}"""
    with db() as c, c.cursor() as cur:
        cur.execute(sql, args)
        rows = cur.fetchall()
    for r in rows:
        r["price"] = float(r["price"]); r.pop("created_at", None)
    return jsonify(count=len(rows), items=rows)

@app.route("/api/filters")
def filters():
    with db() as c, c.cursor() as cur:
        cur.execute("SELECT DISTINCT flavour FROM products ORDER BY flavour")
        fl = [r["flavour"] for r in cur.fetchall()]
        cur.execute("SELECT DISTINCT city FROM suppliers ORDER BY city")
        ci = [r["city"] for r in cur.fetchall()]
    return jsonify(flavours=fl, cities=ci)

@app.route("/api/enquiry", methods=["POST"])
def enquiry():
    d = request.get_json(silent=True) or {}
    name, phone = (d.get("name") or "").strip(), (d.get("phone") or "").strip()
    if not name or not phone.replace("+", "").replace(" ", "").isdigit() or len(phone) < 10:
        return jsonify(error="Enter a valid name and phone number"), 400
    with db() as c, c.cursor() as cur:
        cur.execute("INSERT INTO enquiries (product_id,name,phone,message) VALUES (%s,%s,%s,%s)",
                    (d.get("product_id"), name, phone, (d.get("message") or "")[:500]))
    return jsonify(ok=True), 201

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=os.getenv("FLASK_DEBUG") == "1")
