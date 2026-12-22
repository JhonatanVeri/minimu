import uuid
import bcrypt
import factory
from faker import Faker
from accounts.models import User

fake = Faker('es_CO')


def _hash(plain: str) -> str:
    return bcrypt.hashpw(plain.encode(), bcrypt.gensalt(4)).decode()


class UserFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = User

    id           = factory.LazyFunction(uuid.uuid4)
    name         = factory.LazyFunction(fake.name)
    email        = factory.LazyAttributeSequence(lambda o, n: f'user{n}@test.minimu.com')
    role         = 'TEACHER'
    is_active    = True
    requires_2fa = False
    password     = factory.LazyFunction(lambda: _hash('Test1234!'))

    class Params:
        plain_password = 'Test1234!'
