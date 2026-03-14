from django.urls import path
from . import views

urlpatterns = [
    path('criar_sga', views.criar_sga, name='criar_sga')
]