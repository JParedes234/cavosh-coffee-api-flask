from flask import Flask, Blueprint, request, jsonify
from flask_cors import CORS
from sqlalchemy import create_engine, text

# ============================
# CONFIGURACIÓN DE LA BASE DE DATOS
# ============================
DATABASE_URI = "mysql+mysqlconnector://usuario:password@localhost/tu_db"
engine = create_engine(DATABASE_URI, future=True)

# ============================
# SERVICIOS (Llamadas a procedimientos almacenados)
# ============================
def register_user(email, full_name, password):
    with engine.begin() as conn:  # abre y cierra transacción automáticamente
        sql = text("CALL register_user_sp(:email, :full_name, :password)")
        result = conn.execute(sql, {"email": email, "full_name": full_name, "password": password})
        row = result.fetchone()
        if row:
            return {"id": row[0], "email": row[1]}
        return None

def authenticate_user(email, password):
    with engine.begin() as conn:
        sql = text("CALL login_user_sp(:email, :password)")
        result = conn.execute(sql, {"email": email, "password": password})
        row = result.fetchone()
        if row:
            return {"id": row[0], "email": row[1]}
        return None

# ============================
# BLUEPRINT (rutas de auth)
# ============================
auth_bp = Blueprint("auth", __name__)

@auth_bp.route("/register", methods=["POST"])
def register():
    data = request.get_json()
    try:
        user = register_user(data["email"], data["full_name"], data["password"])
        if user:
            return jsonify({"message": "Usuario registrado exitosamente", "user": user}), 201
        return jsonify({"error": "No se pudo registrar al usuario"}), 400
    except Exception as e:
        return jsonify({"error": str(e)}), 400

@auth_bp.route("/login", methods=["POST"])
def login():
    data = request.get_json()
    auth_user = authenticate_user(data["email"], data["password"])
    if auth_user:
        return jsonify({"message": "Login exitoso", "auth_user": auth_user}), 200
    return jsonify({"error": "Credenciales incorrectas"}), 401

# ============================
# CREACIÓN DE LA APP
# ============================
def create_app():
    app = Flask(__name__)
    CORS(app)  # habilita CORS global
    app.register_blueprint(auth_bp, url_prefix="/api/v1/auth")
    return app

# ============================
# PARA FLASK RUN
# ============================
app = create_app() 
