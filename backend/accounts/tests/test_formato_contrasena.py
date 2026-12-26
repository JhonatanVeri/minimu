import bcrypt

from accounts.models import User


def test_set_password_usa_el_formato_que_verifica_el_login():
    user = User(email='a@example.org', name='A')
    user.set_password('Clave-de-prueba-1')

    assert bcrypt.checkpw(b'Clave-de-prueba-1', user.password.encode())
    assert user.check_password('Clave-de-prueba-1')
    assert not user.check_password('otra')
