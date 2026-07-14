from flask import Flask, jsonify, request
from flask_cors import CORS
import mysql.connector
import os

app = Flask(__name__)
CORS(app)

def get_db_connection():
    return mysql.connector.connect(
        host=os.environ.get("DB_HOST", "localhost"),
        user=os.environ.get("DB_USER", "root"),
        password=os.environ.get("DB_PASSWORD", ""),
        database=os.environ.get("DB_NAME", "stock")
    )

@app.route('/login', methods=['POST'])
def login():
    data = request.json
    name = data.get('name')
    password = data.get('password')
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM users WHERE name = %s AND password = %s", (name, password))
    user = cursor.fetchone()
    cursor.close()
    conn.close()
    if user:
        return jsonify({"id": user["id"], "name": user["name"], "role": user["role"]})
    return jsonify({"error": "Nom d'utilisateur ou mot de passe incorrect"}), 401

@app.route('/articles', methods=['GET'])
def get_articles():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM articles")
    articles = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(articles)

@app.route('/articles/<int:article_id>', methods=['GET'])
def get_article(article_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM articles WHERE id = %s", (article_id,))
    article = cursor.fetchone()
    cursor.close()
    conn.close()
    if article:
        return jsonify(article)
    return jsonify({"error": "Article not found"}), 404

@app.route('/orders', methods=['POST'])
def create_order():
    data = request.json
    article_id = data.get("article_id")
    user_id = data.get("user_id")
    quantity = data.get("quantity", 1)
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    # Check stock
    cursor.execute("SELECT stock FROM articles WHERE id = %s", (article_id,))
    article = cursor.fetchone()
    if not article or article["stock"] < quantity:
        cursor.close()
        conn.close()
        return jsonify({"error": "Not enough stock"}), 400
    # Update stock
    cursor.execute("UPDATE articles SET stock = stock - %s WHERE id = %s", (quantity, article_id))
    # Create order
    cursor.execute(
        "INSERT INTO orders (user_id, article_id, quantity) VALUES (%s, %s, %s)",
        (user_id, article_id, quantity)
    )
    conn.commit()
    order_id = cursor.lastrowid
    cursor.execute("SELECT * FROM orders WHERE id = %s", (order_id,))
    order = cursor.fetchone()
    cursor.close()
    conn.close()
    return jsonify(order), 201

@app.route('/orders', methods=['GET'])
def get_orders():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM orders")
    orders = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(orders)

@app.route('/stock', methods=['GET'])
def get_stock():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT id, title, stock FROM articles")
    stocks = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(stocks)

@app.route('/recommend', methods=['GET'])
def recommend():
    # Recommend the article with the most stock
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM articles ORDER BY stock DESC LIMIT 1")
    recommended = cursor.fetchone()
    cursor.close()
    conn.close()
    if recommended:
        return jsonify([recommended])
    return jsonify([])

@app.route('/total_commands')
def total_commands():
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT COUNT(*) FROM orders")
    total = cursor.fetchone()[0]
    cursor.close()
    conn.close()
    return jsonify({'total_commands': total})

@app.route('/most_requested_item')
def most_requested_item():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT a.title as name, SUM(o.quantity) as quantity
        FROM orders o
        JOIN articles a ON o.article_id = a.id
        GROUP BY o.article_id
        ORDER BY quantity DESC
        LIMIT 1
    """)
    row = cursor.fetchone()
    cursor.close()
    conn.close()
    if row:
        quantity = int(row['quantity']) if row['quantity'] is not None else 0
        return jsonify({'name': row['name'], 'quantity': quantity})
    else:
        return jsonify({'name': '', 'quantity': 0})

@app.route('/commands_per_month')
def commands_per_month():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT DATE_FORMAT(created_at, '%Y-%m') as month, COUNT(*) as total
        FROM orders
        GROUP BY month
        ORDER BY month
    """)
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)

@app.route('/most_requested_item_per_month')
def most_requested_item_per_month():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT 
            DATE_FORMAT(o.created_at, '%Y-%m') as month,
            a.title as name,
            SUM(o.quantity) as total
        FROM orders o
        JOIN articles a ON o.article_id = a.id
        GROUP BY month, o.article_id
        ORDER BY month, total DESC
    """)
    rows = cursor.fetchall()
    result = {}
    for row in rows:
        m = row['month']
        if m not in result:
            result[m] = {'name': row['name'], 'total': row['total']}
    data = [{'month': k, 'name': v['name'], 'total': v['total']} for k, v in result.items()]
    cursor.close()
    conn.close()
    return jsonify(data)

@app.route('/commands_report')
def commands_report():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT o.id, o.created_at as date, u.name as user, a.title as item, o.quantity, o.status
        FROM orders o
        JOIN users u ON o.user_id = u.id
        JOIN articles a ON o.article_id = a.id
        ORDER BY o.created_at DESC
    """)
    rows = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(rows)

@app.route('/commands_to_validate')
def commands_to_validate():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT COUNT(*) as count FROM orders WHERE status = 'pending'")
    row = cursor.fetchone()
    cursor.close()
    conn.close()
    return jsonify({'count': row['count']})

@app.route('/total_articles')
def total_articles():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT COUNT(*) as count FROM articles")
    row = cursor.fetchone()
    cursor.close()
    conn.close()
    return jsonify({'count': row['count']})

@app.route('/orders/<int:order_id>/status', methods=['PUT'])
def update_order_status(order_id):
    data = request.get_json()
    new_status = data.get('status')
    if new_status not in ['pending', 'accepted', 'rejected']:
        return jsonify({'error': 'Invalid status'}), 400
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute(
        "UPDATE orders SET status = %s WHERE id = %s", (new_status, order_id)
    )
    conn.commit()
    cursor.close()
    conn.close()
    return jsonify({'success': True})

@app.route('/accepted_commands_count')
def accepted_commands_count():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT COUNT(*) as count FROM orders WHERE status = 'accepted'")
    row = cursor.fetchone()
    cursor.close()
    conn.close()
    return jsonify({'count': row['count']})

@app.route('/rejected_commands_count')
def rejected_commands_count():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT COUNT(*) as count FROM orders WHERE status = 'rejected'")
    row = cursor.fetchone()
    cursor.close()
    conn.close()
    return jsonify({'count': row['count']})

@app.route('/special_requests', methods=['POST'])
def special_requests():
    data = request.get_json()
    manager_id = data.get('manager_id')
    title = data.get('title')
    description = data.get('description')
    if not manager_id or not title or not description:
        return jsonify({'error': 'Missing fields'}), 400
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute(
        "INSERT INTO special_requests (manager_id, title, description, status) VALUES (%s, %s, %s, %s)",
        (manager_id, title, description, 'pending')
    )
    conn.commit()
    cursor.close()
    conn.close()
    return jsonify({'success': True}), 201

@app.route('/special_requests/<int:manager_id>', methods=['GET'])
def get_special_requests(manager_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute(
        "SELECT id, title, description, status, created_at FROM special_requests WHERE manager_id = %s ORDER BY created_at DESC",
        (manager_id,)
    )
    requests = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(requests)

# Endpoint to create a default user (for testing)
@app.route('/create_user')
def create_user():
    conn = get_db_connection()
    cursor = conn.cursor()
    # Insert a new user with plain-text password
    cursor.execute(
        "INSERT INTO users (name, role, password) VALUES (%s, %s, %s)",
        ('alice', 'professor', 'password123')
    )
    conn.commit()
    cursor.close()
    conn.close()
    return jsonify({'success': True}), 201

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8000, debug=True)