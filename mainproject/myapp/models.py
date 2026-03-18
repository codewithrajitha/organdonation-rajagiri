from django.db import models
from django.contrib.auth.models import User

# Create your models here.

class User_table(models.Model):
    name=models.CharField(max_length=100)
    photo=models.FileField()
    LOGIN=models.ForeignKey(User,on_delete=models.CASCADE)
    email=models.CharField(max_length=100)
    phone= models.CharField(max_length=100)
    place= models.CharField(max_length=100)
    district= models.CharField(max_length=100)
    blood_grp= models.CharField(max_length=100)
    area= models.CharField(max_length=100)

class Hospital(models.Model):
    email = models.CharField(max_length=100)
    name = models.CharField(max_length=100)
    phone = models.CharField(max_length=100)
    place = models.CharField(max_length=100)
    district = models.CharField(max_length=100)
    area = models.CharField(max_length=100)
    photo = models.FileField()
    latitude = models.CharField(max_length=100)
    longitude = models.CharField(max_length=100)
    LOGIN=models.ForeignKey(User,on_delete=models.CASCADE)


class Complaints(models.Model):
    USER = models.ForeignKey(User_table, on_delete=models.CASCADE)
    complaint = models.CharField(max_length=100)
    date=models.DateField()
    reply =models.CharField(max_length=100)

class Charity(models.Model):
    HOSPITAL = models.ForeignKey(Hospital, on_delete=models.CASCADE)
    date = models.DateField()
    name = models.CharField(max_length=100)
    email = models.CharField(max_length=100)
    phone = models.CharField(max_length=100)
    amount = models.CharField(max_length=100)
    photo = models.FileField()

class Blood_bank(models.Model):
    HOSPITAL = models.ForeignKey(Hospital, on_delete=models.CASCADE)
    name = models.CharField(max_length=100)
    phone = models.CharField(max_length=100)
    email = models.CharField(max_length=100)
    LOGIN=models.ForeignKey(User,on_delete=models.CASCADE)

    location = models.CharField(max_length=100)

class Blood_group(models.Model):
    BANK = models.ForeignKey(Blood_bank, on_delete=models.CASCADE)
    quantity = models.CharField(max_length=100)
    status = models.CharField(max_length=100)
    blood_grp = models.CharField(max_length=100)


class Req_Blood(models.Model):
    USER = models.ForeignKey(User_table, on_delete=models.CASCADE)
    Blood_grp = models.ForeignKey(Blood_group, on_delete=models.CASCADE)
    date = models.DateField()
    request = models.CharField(max_length=100)
    name = models.CharField(max_length=100)
    email = models.CharField(max_length=100)
    phone = models.CharField(max_length=100)
    status = models.CharField(max_length=20, default="Pending")
    blockchain_id = models.IntegerField(null=True, blank=True, unique=True)


class Organ(models.Model):
    HOSPITAL = models.ForeignKey(Hospital, on_delete=models.CASCADE)
    date = models.DateField()
    organ_name = models.CharField(max_length=100)
    details = models.CharField(max_length=100)

class Oragan_Req(models.Model):
    USER = models.ForeignKey(User_table, on_delete=models.CASCADE)
    ORGAN =models.ForeignKey(Organ, on_delete=models.CASCADE)
    date = models.DateField()
    status =models.CharField(max_length=100)
    request =models.CharField(max_length=100)
    blockchain_id = models.IntegerField(null=True, blank=True, unique=True)


class Feedback(models.Model):
    USER = models.ForeignKey(User_table, on_delete=models.CASCADE)
    feedback =models.CharField(max_length=100)
    rating =models.CharField(max_length=100)
    date = models.DateField()

class Donation(models.Model):
    USER = models.ForeignKey(User_table, on_delete=models.CASCADE)
    CHARITY = models.ForeignKey(Charity, on_delete=models.CASCADE)
    amount = models.CharField(max_length=100)
    date = models.CharField(max_length=100)
