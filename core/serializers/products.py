from rest_framework import serializers
from core.models import Product
from django.conf import settings
import os


class ProductSerializer(serializers.ModelSerializer):
    category_name = serializers.ReadOnlyField(source='category.name')
    category_slug = serializers.CharField(source='category.slug', read_only=True)
    image = serializers.SerializerMethodField()

    class Meta:
        model = Product
        fields = [
            'id', 'slug', 'name', 'description', 'price', 'stock', 'is_active',
            'category', 'category_name', 'image', 'created_at', 'category_slug'
        ]
        read_only_fields = ['slug', 'category_name', 'created_at']

    def get_image(self, obj):
        if not obj.image:
            return None
        raw_path = str(obj.image)
        if raw_path.startswith('http://') or raw_path.startswith('https://'):
            idx = raw_path.rfind('/media/')
            if idx != -1:
                raw_path = raw_path[idx:]
            else:
                raw_path = os.path.basename(raw_path)
        return f"{settings.MEDIA_URL.rstrip('/')}/{raw_path.lstrip('/')}"