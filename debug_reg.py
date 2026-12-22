from extensions import db
from app import create_app
from auth import register
from flask import Flask
from models import User
import traceback

app = create_app()

def test_manual():
    print("Testing manual insertion...")
    with app.app_context():
        try:
            # Clean up test user
            u = User.query.filter_by(email="debug_v2@test.com").first()
            if u:
                db.session.delete(u)
                db.session.commit()
            
            u = User(
                email="debug_v2@test.com",
                password_hash="hashed",
                role="patient",
                first_name="Debug",
                last_name="User",
                phone="123",
                gender="Male",
                dob=None
            )
            db.session.add(u)
            db.session.commit()
            print("Manual insertion success")
        except Exception:
            traceback.print_exc()

def test_endpoint():
    print("Testing endpoint logic...")
    with app.test_client() as client:
        try:
            res = client.post('/auth/register', json={
                'email': 'endpoint_test_v2@test.com',
                'password': 'password',
                'role': 'patient',
                'first_name': 'Endpoint',
                'last_name': 'Tester',
                'phone': '999',
                'dob': '2000-01-01',
                'gender': 'Female'
            })
            print(f"Status: {res.status_code}")
            if res.status_code != 201:
                print(res.text)
        except Exception:
            traceback.print_exc()

if __name__ == "__main__":
    test_manual()
    test_endpoint()
