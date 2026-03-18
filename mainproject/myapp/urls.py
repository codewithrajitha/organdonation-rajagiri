"""
URL configuration for mainproject project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/5.2/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""
from django.contrib import admin
from django.urls import path

from myapp import views

urlpatterns = [
    path('adminhome', views.adminhome),
    path('login_page/',views.login_page),
    path('login_post/',views.login_post),
    path('logout_all/',views.logout_all),
    path('landingpage/',views.landingpage),


    path('add_hospital/',views.admin_add_hospital),
    path('admin_add_hospital_POST/',views.admin_add_hospital_POST),

    path('hospital_add_bloodgrp/<id>',views.hospital_add_bloodgrp),
    path('hospital_add_bloodgrp_post/',views.hospital_add_bloodgrp_post),

    path('admin_change_pass/',views.admin_change_pass),
    path('admin_edit_hospital/<id>',views.admin_edit_hospital),
    path('admin_edit_hospital_post/',views.admin_edit_hospital_post),
    path('admin_sendreply/<id>',views.admin_sendreply),
    path('admin_sendreply_post/',views.admin_sendreply_post),
    path('admin_view_bloodbank/',views.admin_view_bloodbank),
    path('admin_view_charity/',views.admin_view_charity),
    path('admin_view_complaint/',views.admin_view_complaint),
    path('admin_view_complaint_post/',views.admin_view_complaint_post),
    path('admin_view_feedback/',views.admin_view_feedback),
    path('admin_view_hospital/',views.admin_view_hospital),
    path('admin_delete_hospital/<id>',views.admin_delete_hospital),
    path('admin_view_user/',views.admin_view_user),

    #*********************************************

    path('hospital_add_bloodbank/',views.hospital_add_bloodbank),
    path('hospital_add_bloodbank_post/',views.hospital_add_bloodbank_post),

    path('hospital_add_charity/',views.hospital_add_charity),
    path('hospital_add_charity_post/',views.hospital_add_charity_post),
    path('hospital_change_pass/',views.hospital_change_pass),


    path('hospital_update_profile/',views.hospital_update_profile),
    path('hospital_update_profile_post/',views.hospital_update_profile_post),
    path('hospital_view_bloodbank/',views.hospital_view_bloodbank),
    path('hospital_delete_bloodbank/<id>',views.hospital_delete_bloodbank),

    path('hospital_edit_bloodbank/<id>',views.hospital_edit_bloodbank),
    path('hospital_edit_bloodbank_post/',views.hospital_edit_bloodbank_post),

    path('hospital_view_charity/',views.hospital_view_charity),
    path('hospital_view_donation/',views.hospital_view_donation),
    path('hospital_view_profile/',views.hospital_view_profile),
    path('hospitalhome/', views.hospitalhome),
    path('hospital_delete_charity/<id>', views.hospital_delete_charity),
    path('hospital_edit_charity_get/<id>', views.hospital_edit_charity_get),
    path('hospital_edit_charity_post/', views.hospital_edit_charity_post),
    path('hospital_view_bloodgrp/', views.hospital_view_bloodgrp),
    path('hospital_edit_bloodgrp/<id>', views.hospital_edit_bloodgrp),
    path('hospital_edit_bloodgrp_post/', views.hospital_edit_bloodgrp_post),
    path('hospital_delete_bloodgrp/<id>', views.hospital_delete_bloodgrp),
    path('change_password_post/', views.change_password_post),
    path('hospital_add_organ/', views.hospital_add_organ),
    path('hospital_add_organ_post/', views.hospital_add_organ_post),

    path('hospital_view_organ/', views.hospital_view_organ),
    path('hospital_view_organ_requests/<id>', views.hospital_view_organ_requests),
    path('accept_organ_request/<id>', views.accept_organ_request),
    path('reject_organ_request/<id>', views.reject_organ_request),

    path('hospital_delete_organ/<int:id>/', views.hospital_delete_organ),

    path('hospital_edit_organ_get/<int:id>/', views.hospital_edit_organ_get),
    path('hospital_edit_organ_post/', views.hospital_edit_organ_post),
    path('hospital_view_donations/<id>', views.hospital_view_donations),
    path('hospital_edit_organ_getss/<id>', views.hospital_edit_organ_getss),
    ################################################################
    path('bloodbank_home/', views.bloodbank_home),
    path('bloodbank_profile/', views.bloodbank_profile),
    path('bloodbank_update_profile_get/', views.bloodbank_update_profile_get),
    path('bloodbank_update_profile_post/', views.bloodbank_update_profile_post),
    path('bloodbank_change_password/', views.bloodbank_change_password),
    path('bloodbank_change_password_post/', views.bloodbank_change_password_post),
    path('view_blood_group/', views.view_blood_group),
    path('bloodbank_update_quantity/<int:id>', views.bloodbank_update_quantity),
    path('bloodbank_update_quantity_post/', views.bloodbank_update_quantity_post),
    path('view_blood_requests/', views.view_blood_requests),
    path('accept_request/<int:id>', views.accept_request),
    path('reject_request/<int:id>', views.reject_request),

###########################################################################################
    path('userregister/', views.userregister),
    path('user_logins/', views.user_logins),
    path('userview_profile/', views.userview_profile),
    path('useredit_profile/', views.useredit_profile),
    path('user_view_all_hospitals/', views.user_view_all_hospitals),
    path('user_view_charities/', views.user_view_charities),
    path('user_view_bloodbanks/', views.user_view_bloodbanks),
    path('user_view_blood_groups/<bank_id>/', views.user_view_blood_groups),
    path('user_request_blood/', views.user_request_blood),
    path('user_view_my_blood_requests/', views.user_view_my_blood_requests),
    path('user_change_password/', views.user_change_password),
    path('user_send_complaint/', views.user_send_complaint),
    path('user_view_complaints/', views.user_view_complaints),
    path('user_send_feedback/', views.user_send_feedback),
    path("save_donation/", views.save_donation),
    path('user_view_donations/', views.user_view_donations),
    path('user_view_organs/<int:hospital_id>', views.user_view_organs),
    path('send_organ_request/', views.send_organ_request),
    path('user_view_blood_from_blockchain/', views.user_view_blood_from_blockchain),
    path('user_view_organ_from_blockchain/', views.user_view_organ_from_blockchain),

]
