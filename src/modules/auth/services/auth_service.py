from src.modules.auth.models.user import User
from src.modules.auth.models.person import Person
from src.modules.auth.models.auth_token import AuthToken
from src.extensions import db
from datetime import datetime, timedelta
import uuid
from hashlib import sha256
from sqlalchemy import text

def register_user(email, full_name, password):
    conn = db.engine.connect()

    # 1. Crear persona
    person_sql = text("""
        INSERT INTO people (full_name)
        VALUES (:full_name)
    """)

    result = conn.execute(person_sql, {"full_name": full_name})
    person_id = result.lastrowid

    # 2. Crear usuario
    password_hash = sha256(password.encode("utf-8")).hexdigest()

    user_sql = text("""
        INSERT INTO users (person_id, email, password_hash)
        VALUES (:person_id, :email, :password_hash)
    """)

    result = conn.execute(user_sql, {
        "person_id": person_id,
        "email": email,
        "password_hash": password_hash
    })

    user_id = result.lastrowid
    conn.commit()

    return {
        "id": user_id,
        "email": email,
        "person_id": person_id
    }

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
    conn = db.engine.connect()

    password_hash = sha256(password.encode("utf-8")).hexdigest()

    sql = text("""
        SELECT id, email, password_hash, person_id, is_active
        FROM users
        WHERE email = :email
        LIMIT 1
    """)

    row = conn.execute(sql, {"email": email}).fetchone()

    if not row:
        return None

    if row.password_hash != password_hash:
        return None

    if not row.is_active:
        return None

    # Opcional: actualizar fecha de último login
    update_login = text("""
        UPDATE users
        SET last_login_at = CURRENT_TIMESTAMP
        WHERE id = :id
    """)

    conn.execute(update_login, {"id": row.id})
    conn.commit()

    return {
        "id": row.id,
        "email": row.email,
        "person_id": row.person_id
    }
