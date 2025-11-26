from flask import Blueprint, request, jsonify
from src.modules.auth.services.auth_service import register_user, authenticate_user

auth_bp = Blueprint('auth', __name__)

@auth_bp.route('/register', methods=['POST'])
def register():
    data = request.get_json()
    try:
        user = register_user(data['email'], data['full_name'], data['password'])
        return jsonify({
            "message": "Usuario registrado exitosamente",
            "user": {"id": user.id, "email": user.email}
        }), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400

# @auth_bp.route('/login', methods=['POST'])
# def login():
#     data = request.get_json()
#     auth_token = authenticate_user(data['email'], data['password'])
#     if auth_token:
#         return jsonify({
#             "message": "Login exitoso",
#             "auth_token": auth_token.jti
#         }), 200
#     else:
#         return jsonify({"error": "Credenciales incorrectas"}), 401

@auth_bp.route('/login', methods=['POST'])
def login():
    data = request.get_json()
    auth_user = authenticate_user(data['email'], data['password'])
    if auth_user:
        return jsonify({
            "message": "Login exitoso",
            "auth_user": auth_user.email
        }), 200
    else:
        return jsonify({"error": "Credenciales incorrectas"}), 401
