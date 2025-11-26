from flask import Flask
from src.modules.auth.routes.v1.auth_routes import auth_bp
from src.extensions import db
from config import Config

def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    app.register_blueprint(auth_bp, url_prefix='/api/v1/auth')

    db.init_app(app)

    return app
