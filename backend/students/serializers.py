from rest_framework import serializers
from .models import Parent, Student, StudentImport
from academic.models import Group, Grade


class ParentSerializer(serializers.ModelSerializer):
    name  = serializers.CharField(source='user.name', read_only=True)
    email = serializers.CharField(source='user.email', read_only=True)

    class Meta:
        model  = Parent
        fields = ['user', 'name', 'email', 'phone', 'created_at']
        read_only_fields = ['user', 'created_at']


class StudentSerializer(serializers.ModelSerializer):
    name        = serializers.CharField(source='user.name', read_only=True)
    email       = serializers.CharField(source='user.email', read_only=True)
    grade_name  = serializers.CharField(source='grade.name', read_only=True)
    group_name  = serializers.CharField(source='group.name', read_only=True)
    parent_name = serializers.CharField(source='parent.user.name', read_only=True)

    class Meta:
        model  = Student
        fields = [
            'user', 'name', 'email',
            'parent', 'parent_name',
            'group', 'group_name',
            'grade', 'grade_name',
            'institution', 'document_number',
            'enrolled_at', 'created_at',
        ]
        read_only_fields = ['user', 'enrolled_at', 'created_at']

    def validate_document_number(self, value):
        value = value.strip()
        if not value:
            raise serializers.ValidationError('El número de documento no puede estar vacío.')
        if not value.replace('-', '').replace('.', '').isalnum():
            raise serializers.ValidationError(
                'El documento solo puede contener letras, números, guiones y puntos.'
            )
        return value

    def validate(self, data):
        institution = data.get('institution')
        grade       = data.get('grade')
        group       = data.get('group')
        document    = data.get('document_number')

        # Documento único por institución (solo en creación)
        if self.instance is None and document and institution:
            if Student.objects.filter(
                institution=institution,
                document_number=document
            ).exists():
                raise serializers.ValidationError(
                    {'document_number': 'Ya existe un estudiante con ese documento en esta institución.'}
                )

        # El grado debe pertenecer a la institución
        if grade and institution:
            if not Grade.objects.filter(id=grade.id, institution=institution).exists():
                raise serializers.ValidationError(
                    {'grade': 'El grado no pertenece a la institución indicada.'}
                )

        # El grupo debe pertenecer al grado
        if group and grade:
            if not Group.objects.filter(id=group.id, grade=grade).exists():
                raise serializers.ValidationError(
                    {'group': 'El grupo no pertenece al grado indicado.'}
                )

        return data


class StudentImportSerializer(serializers.ModelSerializer):
    class Meta:
        model  = StudentImport
        fields = [
            'id', 'institution', 'uploaded_by', 'file_name',
            'total_rows', 'status', 'error_detail',
            'created_at', 'processed_at'
        ]
        read_only_fields = [
            'id', 'total_rows', 'status', 'error_detail',
            'created_at', 'processed_at'
        ]
