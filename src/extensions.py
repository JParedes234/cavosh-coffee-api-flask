from flask_sqlalchemy import SQLAlchemy
from flask_migrate import Migrate
from flask import Flask
from flask_cors import CORS

db = SQLAlchemy()
migrate = Migrate()
cors = CORS()