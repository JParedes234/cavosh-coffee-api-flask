from src.extensions import db

class AuthTokenType(db.Model):
    __tablename__ = 'auth_token_types'

    id = db.Column(db.Integer, primary_key=True)
    code = db.Column(db.String(20), unique=True, nullable=False)
    name = db.Column(db.String(50), nullable=False)
    description = db.Column(db.String(255), nullable=True)
    expires_in_minutes = db.Column(db.Integer, default=1440)
    is_active = db.Column(db.Boolean, default=True)

    auth_tokens = db.relationship('AuthToken', backref='type', lazy=True)

class AuthToken(db.Model):
    __tablename__ = 'auth_tokens'

    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey('users.id'), nullable=False)
    type_id = db.Column(db.Integer, db.ForeignKey('auth_token_types.id'), nullable=False)
    token_hash = db.Column(db.String(255), nullable=False)
    jti = db.Column(db.String(36), unique=True, nullable=False)
    issued_at = db.Column(db.DateTime, default=db.func.current_timestamp())
    expires_at = db.Column(db.DateTime, nullable=False)
    revoked_at = db.Column(db.DateTime, nullable=True)

    user = db.relationship('User', backref='auth_tokens', lazy=True)

    def __repr__(self):
        return f"<AuthToken {self.jti}>"
