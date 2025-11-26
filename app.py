from flask import Flask, request, jsonify
from flask_cors import CORS
import mysql.connector
import hashlib


def get_db_connection():
    try:
        return mysql.connector.connect(
            host="localhost",
            user="root",
            password="",
            database="senati_vi_cavoshcafe_flask"
        )
    except mysql.connector.Error as err:
        print("Error de conexión:", err)
        return None

app = Flask(__name__)
CORS(app)


@app.route("/")
def home():
    return jsonify({"message": "API funcionando"})

@app.route("/api/v1/auth/register", methods=["POST"])
def register():
    data = request.get_json()

    if not data or "email" not in data or "full_name" not in data or "password" not in data:
        return jsonify({"error": "Faltan campos: email, full_name, password"}), 400

    conn = get_db_connection()
    if not conn:
        return jsonify({"error": "No se pudo conectar a MySQL"}), 500

    cursor = conn.cursor(dictionary=True)
    try:
        hashed_password = hashlib.sha256(data["password"].encode("utf-8")).hexdigest()

        cursor.callproc("register_user_sp", [
            data["email"],
            data["full_name"],
            hashed_password
        ])

        user = None
        for result in cursor.stored_results():
            user = result.fetchone()

        conn.commit()

        return jsonify({
            "message": "Usuario registrado correctamente",
            "user": user
        }), 201

    except mysql.connector.Error as err:
        return jsonify({"error": str(err)}), 500

    finally:
        cursor.close()
        conn.close()

@app.route("/api/v1/auth/login", methods=["POST"])
def login():
    data = request.get_json()

    if not data or "email" not in data or "password" not in data:
        return jsonify({"error": "Faltan datos: email, password"}), 400

    conn = get_db_connection()
    if not conn:
        return jsonify({"error": "No se pudo conectar a MySQL"}), 500

    cursor = conn.cursor(dictionary=True)
    try:
        hashed_password = hashlib.sha256(data["password"].encode("utf-8")).hexdigest()

        cursor.callproc("login_user_sp", [
            data["email"],
            hashed_password
        ])

        login_result = None
        for result in cursor.stored_results():
            login_result = result.fetchone()

        return jsonify(login_result), 200

    except mysql.connector.Error as err:
        return jsonify({"error": str(err)}), 500

    finally:
        cursor.close()
        conn.close()


@app.errorhandler(400)
def bad_request(e):
    return jsonify({"error": "Solicitud incorrecta"}), 400

@app.errorhandler(404)
def not_found(e):
    return jsonify({"error": "Recurso no encontrado"}), 404

@app.errorhandler(500)
def server_error(e):
    return jsonify({"error": "Error interno del servidor"}), 500

if __name__ == "__main__":
    app.run(debug=True)
