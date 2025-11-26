from src.extensions import db
from sqlalchemy import text

def register_user(email, full_name, password):
    sql = text("""
        CALL register_user_sp(:email, :full_name, :password)
    """)

    result = db.session.execute(
        sql,
        {"email": email, "full_name": full_name, "password": password}
    )

    row = result.fetchone()
    db.session.commit()

    if row:
        return {"id": row.id, "email": row.email}

    return None


def authenticate_user(email, password):
    sql = text("""
        CALL login_user_sp(:email, :password)
    """)

    result = db.session.execute(
        sql,
        {"email": email, "password": password}
    )

    row = result.fetchone()

    if row:
        return {"id": row.id, "email": row.email}

    return None
