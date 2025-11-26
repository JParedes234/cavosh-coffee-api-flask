from flask import Flask, request
import mysql.connector
from mysql.connector import Error

DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "",
    "database": "CavoshCafe"
}

def dict_factory(cursor, row):
    d = {}
    for idx, col in enumerate(cursor.column_names):
        d[col] = row[idx]
    return d

def ejecutar_sp(sp_name, params=None, fetchone=False):
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        if params:
            cursor.callproc(sp_name, params)
        else:
            cursor.callproc(sp_name)

        results = []
        for result in cursor.stored_results():
            rows = result.fetchall()
            for row in rows:
                results.append(dict_factory(result, row))

        cursor.close()
        conn.commit()
        conn.close()
        if fetchone:
            return results[0] if results else None
        return results
    except Error as e:
        return {"error": str(e)}

app = Flask(__name__)

@app.route("/api/v1/cliente", methods=["POST"])
def crear_cliente():
    if not request.is_json:
        return {"error": "Se requiere JSON"}, 400
    data = request.get_json()
    id = data.get("id", 0)
    nombres = data.get("nombres")
    correo = data.get("correo")
    passwordd = data.get("passwordd")
    resultado = ejecutar_sp("sp_setCliente", [id, nombres, correo, passwordd], fetchone=True)    
    if (resultado['error']):
        return {
            "mensaje": "No se pudo crear el cliente",
            "respuesta": resultado
        }, 409

    return {
            "mensaje": "Cliente creado correctamente",
            "respuesta": resultado
        }, 201

@app.route("/api/v1/cliente/login", methods=["GET"])
def login_cliente():
    if not request.is_json:
        return {"error": "Se requiere JSON"}, 400
    data = request.get_json()
    correo = data.get("correo")
    passwordd = data.get("passwordd")
    user = ejecutar_sp("sp_getCliente", [correo, passwordd], fetchone=True)
    if user:
        return user
    return {"error": "Credenciales incorrectas"}, 401

@app.route("/api/v1/cliente/codigo", methods=["POST"])
def generar_codigo():
    if not request.is_json:
        return {"error": "Se requiere JSON"}, 400
    data = request.get_json()
    correo = data.get("correo")
    codigo = ejecutar_sp("sp_getClienteCodigo", [correo], fetchone=True)
    if codigo:
        return codigo
    return {"error": "Codigo no generado"}, 401

@app.route("/api/v1/cliente/codigo/verificar", methods=["POST"])
def verificar_codigo():
    if not request.is_json:
        return {"error": "Se requiere JSON"}, 400
    data = request.get_json()
    id = data.get("id")
    codigo = data.get("codigo")
    resultado = ejecutar_sp("sp_getClienteCodigoValidar", [id, codigo], fetchone=True)
    if resultado:
        return {
            "mensaje": "Codigo encontrado",
            "respuesta": resultado,
        }
    return {"error": "Codigo no generado"}, 401

if __name__ == "__main__":
    app.run(debug=True, port=3000, threaded=True)
