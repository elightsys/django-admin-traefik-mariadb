#!/usr/bin/env python
"""
Create a default superuser if none exists
"""
import os
import sys
import django

# Django setup
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'app.settings')
django.setup()

from django.contrib.auth import get_user_model

def main():
    User = get_user_model()
    
    # Check if any superuser exists
    if User.objects.filter(is_superuser=True).exists():
        print('Superuser already exists. Skipping creation.')
        return
    
    # Create default superuser
    username = os.environ.get('DJANGO_SUPERUSER_USERNAME', 'admin')
    email = os.environ.get('DJANGO_SUPERUSER_EMAIL', 'admin@example.com')
    password = os.environ.get('DJANGO_SUPERUSER_PASSWORD', 'changeme')
    
    User.objects.create_superuser(
        username=username,
        email=email,
        password=password
    )
    
    print(f'Superuser "{username}" created successfully!')

if __name__ == '__main__':
    main()