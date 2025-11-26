from src.modules.auth.models.user import User
from src.modules.auth.models.person import Person
from src.modules.auth.models.auth_token import AuthToken
from src.extensions import db
from datetime import datetime, timedelta
import uuid
from hashlib import sha256

def register_user(email, full_name, password):
    person = Person(full_name=full_name)
    db.session.add(person)
    db.session.commit()

    password_hash = sha256(password.encode('utf-8')).hexdigest()
    user = User(email=email, password_hash=password_hash, person_id=person.id)
    db.session.add(user)
    db.session.commit()  

    # token_jti = str(uuid.uuid4())
    # expires_at = datetime.utcnow() + timedelta(hours=24)
    # token_hash = sha256(token_jti.encode('utf-8')).hexdigest()

    # auth_token = AuthToken(user_id=user.id, type_id=1, token_hash=token_hash, jti=token_jti, expires_at=expires_at)
    # db.session.add(auth_token)
    # db.session.commit()

    # return user, auth_token
    return user

# def authenticate_user(email, password):
#     user = User.query.filter_by(email=email).first()

#     if user and user.password_hash == sha256(password.encode('utf-8')).hexdigest():
#         # Crear un token si la autenticación es exitosa
#         token_jti = str(uuid.uuid4())
#         expires_at = datetime.utcnow() + timedelta(hours=24)
#         token_hash = sha256(token_jti.encode('utf-8')).hexdigest()

#         auth_token = AuthToken(user_id=user.id, type_id=1, token_hash=token_hash, jti=token_jti, expires_at=expires_at)
#         db.session.add(auth_token)
#         db.session.commit()

#         return auth_token

#     return None

def authenticate_user(email, password):
    user = User.query.filter_by(email=email).first()

    if user and user.password_hash == sha256(password.encode('utf-8')).hexdigest():
        return user

    return None
