from rest_framework import serializers


class LoginSerializer(serializers.Serializer):
    email    = serializers.EmailField()
    password = serializers.CharField(write_only=True)

    def validate_email(self, value):
        return value.lower().strip()
    
class TOTPSetupSerializer(serializers.Serializer):
    user_id = serializers.UUIDField()

class TOTPVerifySerializer(serializers.Serializer):
    user_id = serializers.UUIDField()
    code    = serializers.CharField(min_length=6, max_length=6)