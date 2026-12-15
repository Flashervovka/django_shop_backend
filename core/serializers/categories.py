from rest_framework import serializers
from core.models import Category
from django.conf import settings
import os


class CategorySerializer(serializers.ModelSerializer):
    image = serializers.SerializerMethodField()

    class Meta:
        model = Category
        fields = ['id', 'name', 'slug', 'description', 'image']

    def get_image(self, obj):
        if not obj.image:
            return None
        raw_path = str(obj.image)
        # Если в базе полный URL — отрезаем домен, оставляем только путь после /media/
        if raw_path.startswith('http://') or raw_path.startswith('https://'):
            idx = raw_path.rfind('/media/')
            if idx != -1:
                raw_path = raw_path[idx:]
            else:
                raw_path = os.path.basename(raw_path)
        return f"{settings.MEDIA_URL.rstrip('/')}/{raw_path.lstrip('/')}"