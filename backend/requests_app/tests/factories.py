import uuid
import factory
from faker import Faker
from requests_app.models import InstitutionRequest

fake = Faker('es_CO')


class InstitutionRequestFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = InstitutionRequest

    institution_name = factory.LazyFunction(lambda: fake.company()[:100])
    nit              = factory.LazyAttributeSequence(lambda o, n: f'9001{n:05d}-1')
    rector_name      = factory.LazyFunction(fake.name)
    rector_email     = factory.LazyAttributeSequence(lambda o, n: f'rector{n}@test.minimu.com')
    rector_phone     = factory.LazyFunction(fake.phone_number)
    city             = factory.LazyFunction(fake.city)
    country          = 'Colombia'
    primary_color    = '#2E5E1E'
    secondary_color  = '#C9A84C'
    grading_min      = 0
    grading_max      = 5
    period_mode      = 'SEMESTER'
    status           = 'PENDING'
    enable_parents   = False
