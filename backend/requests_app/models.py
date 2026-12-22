import uuid
from django.db import models


class InstitutionRequest(models.Model):
    id                      = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    institution_name        = models.CharField(max_length=200)
    nit                     = models.CharField(max_length=20, unique=True)
    rector_name             = models.CharField(max_length=200)
    rector_email            = models.EmailField(max_length=254, unique=True)
    rector_phone            = models.CharField(max_length=20, null=True, blank=True)
    city                    = models.CharField(max_length=100, null=True, blank=True)
    country                 = models.CharField(max_length=100, default='Colombia')
    logo_url                = models.TextField(null=True, blank=True)
    primary_color           = models.CharField(max_length=7, default='#2E5E1E')
    secondary_color         = models.CharField(max_length=7, default='#C9A84C')
    grading_min             = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    grading_max             = models.DecimalField(max_digits=5, decimal_places=2, default=5)
    period_mode             = models.CharField(max_length=20, default='SEMESTER')
    weeks_per_period        = models.SmallIntegerField(default=16)
    min_graded_activities   = models.SmallIntegerField(default=3)
    activity_loss_threshold = models.SmallIntegerField(default=3)
    at_risk_threshold       = models.SmallIntegerField(default=2)
    status                  = models.CharField(max_length=20, default='PENDING')
    rejection_reason        = models.TextField(null=True, blank=True)
    reviewed_by             = models.ForeignKey(
        'accounts.User', null=True, blank=True,
        on_delete=models.SET_NULL, db_column='reviewed_by'
    )
    reviewed_at             = models.DateTimeField(null=True, blank=True)
    created_at              = models.DateTimeField(auto_now_add=True)
    updated_at              = models.DateTimeField(auto_now=True)
    enable_parents          = models.BooleanField(default=False)

    class Meta:
        managed  = False
        db_table = 'institution_request'
