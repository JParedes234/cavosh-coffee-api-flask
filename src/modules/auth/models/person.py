from src.extensions import db

class Person(db.Model):
    __tablename__ = 'people'

    id = db.Column(db.BigInteger, primary_key=True)
    full_name = db.Column(db.String(100), nullable=False)
    created_at = db.Column(db.DateTime, default=db.func.current_timestamp())
    updated_at = db.Column(db.DateTime, default=db.func.current_timestamp(), onupdate=db.func.current_timestamp())

    # user = db.relationship('User', uselist=False, backref='person')

    def __repr__(self):
        return f"<Person {self.full_name}>"
