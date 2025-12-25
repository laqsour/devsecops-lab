#!/bin/bash

echo "🔧 Application des corrections de sécurité..."

# Code API sécurisé
cat > api/app.py << 'SECURED'
from flask import Flask, request, jsonify
import sqlite3
import bcrypt
import re
import os

app = Flask(__name__)

# Secret depuis variable d'environnement
SECRET_KEY = os.environ.get('SECRET_KEY', 'change-me-in-production')

def validate_username(username):
    """Valide le format du username"""
    if not username or len(username) > 50:
        return False
    return re.match(r'^[a-zA-Z0-9_-]+$', username) is not None

@app.route("/login", methods=["POST"])
def login():
    try:
        data = request.get_json()
        if not data:
            return jsonify({"error": "Invalid JSON"}), 400
            
        username = data.get("username")
        password = data.get("password")
        
        # Validation des entrées
        if not username or not password:
            return jsonify({"error": "Missing credentials"}), 400
        
        if not validate_username(username):
            return jsonify({"error": "Invalid username format"}), 400
        
        # Requête SQL paramétrée (protection contre SQL injection)
        conn = sqlite3.connect("users.db")
        cursor = conn.cursor()
        cursor.execute("SELECT password_hash FROM users WHERE username=?", (username,))
        result = cursor.fetchone()
        conn.close()
        
        if result and bcrypt.checkpw(password.encode(), result[0].encode()):
            return jsonify({"status": "success", "user": username})
        
        return jsonify({"status": "error", "message": "Invalid credentials"}), 401
        
    except Exception as e:
        return jsonify({"error": "Internal server error"}), 500

@app.route("/hash", methods=["POST"])
def hash_password():
    try:
        data = request.get_json()
        if not data:
            return jsonify({"error": "Invalid JSON"}), 400
            
        pwd = data.get("password", "")
        
        if not pwd or len(pwd) < 8:
            return jsonify({"error": "Password must be at least 8 characters"}), 400
        
        # Utilisation de bcrypt au lieu de MD5
        hashed = bcrypt.hashpw(pwd.encode(), bcrypt.gensalt())
        return jsonify({"hash": hashed.decode()})
        
    except Exception as e:
        return jsonify({"error": "Internal server error"}), 500

@app.route("/compute", methods=["POST"])
def compute():
    try:
        data = request.get_json()
        if not data:
            return jsonify({"error": "Invalid JSON"}), 400
            
        num1 = data.get("num1", 0)
        num2 = data.get("num2", 0)
        operation = data.get("operation", "add")
        
        # Remplacement de eval() par des opérations sûres
        operations = {
            "add": lambda x, y: x + y,
            "subtract": lambda x, y: x - y,
            "multiply": lambda x, y: x * y,
            "divide": lambda x, y: x / y if y != 0 else None
        }
        
        if operation not in operations:
            return jsonify({"error": "Invalid operation"}), 400
        
        result = operations[operation](float(num1), float(num2))
        if result is None:
            return jsonify({"error": "Division by zero"}), 400
            
        return jsonify({"result": result})
        
    except Exception as e:
        return jsonify({"error": "Invalid input"}), 400

@app.route("/hello", methods=["GET"])
def hello():
    return jsonify({"message": "Welcome to the secured DevSecOps API", "version": "2.0"})

@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "healthy"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
SECURED

# Dockerfile sécurisé avec Alpine
cat > Dockerfile << 'DOCKERFILE'
FROM python:3.11-alpine

WORKDIR /app

# Créer un utilisateur non-root
RUN addgroup -g 1000 appgroup && \
    adduser -D -u 1000 -G appgroup appuser

# Copier les fichiers
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY api/ .

# Changer les permissions
RUN chown -R appuser:appgroup /app

# Utiliser l'utilisateur non-root
USER appuser

EXPOSE 5000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')"

CMD ["python", "app.py"]
DOCKERFILE

# Mettre à jour requirements.txt
cat > requirements.txt << 'REQUIREMENTS'
flask==3.0.0
bcrypt==4.1.2
REQUIREMENTS

echo "✅ Corrections appliquées avec succès!"
echo ""
echo "📝 Changements effectués:"
echo "  - Requêtes SQL paramétrées"
echo "  - Validation des entrées utilisateur"
echo "  - Bcrypt au lieu de MD5"
echo "  - Suppression de eval() et subprocess"
echo "  - Image Docker Alpine"
echo "  - Utilisateur non-root dans Docker"
echo "  - Dépendances mises à jour"
echo "  - Gestion des erreurs"
echo ""
echo "🚀 Pour pousser les corrections:"
echo "   git add ."
echo "   git commit -m 'Fix: Secured all vulnerabilities'"
echo "   git push"
