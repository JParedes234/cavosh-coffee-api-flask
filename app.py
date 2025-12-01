from flask import Flask, request
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy import Integer, String, DateTime
import random
from datetime import datetime, timedelta

app = Flask(__name__)

DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "",
    "database": "CavoshCafe"
}

SQLALCHEMY_DATABASE_URI = f"mysql+pymysql://{DB_CONFIG['user']}:{DB_CONFIG['password']}@{DB_CONFIG['host']}/{DB_CONFIG['database']}"

app.config['SQLALCHEMY_DATABASE_URI'] = SQLALCHEMY_DATABASE_URI
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

db = SQLAlchemy(app)

class Cliente(db.Model):
    __tablename__ = 'cliente'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    nombres = db.Column(db.String(30), nullable=False)
    correo = db.Column(db.String(30), unique=True, nullable=False)
    passwordd = db.Column(db.String(20), nullable=False)

    def __repr__(self):
        return f"<Cliente(id={self.id}, nombres={self.nombres}, correo={self.correo})>"

class CodigoVerificacion(db.Model):
    __tablename__ = 'codigoverificacion'

    idcliente = db.Column(db.Integer, db.ForeignKey('cliente.id'), primary_key=True)
    codigo = db.Column(db.Integer, primary_key=True)
    fechacaducidad = db.Column(db.DateTime, nullable=False)

    cliente = db.relationship('Cliente', back_populates="codigos")

Cliente.codigos = db.relationship('CodigoVerificacion', back_populates="cliente", lazy=True)

with app.app_context():
    db.create_all()

@app.route("/api/v1/cliente", methods=["POST"])
def crear_cliente():
    if not request.is_json:
        return {"error": "Se requiere JSON"}, 400
    data = request.get_json()
    nombres = data.get("nombres")
    correo = data.get("correo")
    passwordd = data.get("passwordd")

    if Cliente.query.filter_by(correo=correo).first():
        return {"error": "Correo ya está registrado"}, 409

    nuevo_cliente = Cliente(nombres=nombres, correo=correo, passwordd=passwordd)
    db.session.add(nuevo_cliente)
    db.session.commit()

    return {"mensaje": "Cliente creado correctamente", "cliente": {"id": nuevo_cliente.id, "nombres": nuevo_cliente.nombres, "correo": nuevo_cliente.correo}}, 201

@app.route("/api/v1/cliente/login", methods=["POST"])
def login_cliente():
    if not request.is_json:
        return {"error": "Se requiere JSON"}, 400
    data = request.get_json()
    correo = data.get("correo")
    passwordd = data.get("passwordd")

    cliente = Cliente.query.filter_by(correo=correo, passwordd=passwordd).first()
    if cliente:
        return {"mensaje": "Login exitoso", "cliente": {"id": cliente.id, "nombres": cliente.nombres, "correo": cliente.correo}}, 200
    return {"error": "Credenciales incorrectas"}, 401

@app.route("/api/v1/cliente/codigo", methods=["POST"])
def generar_codigo():
    if not request.is_json:
        return {"error": "Se requiere JSON"}, 400
    data = request.get_json()
    correo = data.get("correo")

    cliente = Cliente.query.filter_by(correo=correo).first()
    if not cliente:
        return {"error": "Correo no está registrado"}, 404

    codigo = random.randint(1000, 9999)
    fechacaducidad = datetime.now() + timedelta(minutes=5)

    codigo_generado = CodigoVerificacion(idcliente=cliente.id, codigo=codigo, fechacaducidad=fechacaducidad)
    db.session.add(codigo_generado)
    db.session.commit()

    return {"mensaje": "Código generado", "codigo": codigo, "fechacaducidad": fechacaducidad}, 200

@app.route("/api/v1/cliente/codigo/verificar", methods=["POST"])
def verificar_codigo():
    if not request.is_json:
        return {"error": "Se requiere JSON"}, 400
    data = request.get_json()
    idCliente = data.get("id")
    codigo = data.get("codigo")

    codigoverificacion = CodigoVerificacion.query.filter_by(idcliente=idCliente).order_by(CodigoVerificacion.fechacaducidad.desc()).first()

    if not codigoverificacion:
        return {"error": "Código no encontrado"}, 404

    if codigoverificacion.codigo == codigo:
        hora_actual = datetime.now()
        hora_fechacaducidad = datetime.strptime(codigoverificacion.fechacaducidad, "%H:%M:%S").time()
        fecha_fechacaducidad = datetime.combine(hora_actual.date(), hora_fechacaducidad)
        tiempo_restante = fecha_fechacaducidad - hora_actual

        if tiempo_restante < timedelta(0): 
            return {"error": "Código expirado"}, 401
        
        minutos_restantes = tiempo_restante.total_seconds() // 60
        return {"mensaje": "Código verificado", "minutos_restantes": minutos_restantes}, 200
    return {"error": "Código incorrecto"}, 401

if __name__ == "__main__":
    app.run(debug=True, port=3000, threaded=True)
