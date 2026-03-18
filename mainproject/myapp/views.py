from datetime import datetime

from django.contrib import messages
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.hashers import make_password
from django.core.files.storage import FileSystemStorage
from django.http import JsonResponse
from django.shortcuts import render, redirect
from django.contrib.auth.models import User, Group

# Create your views here.
from myapp.blockchain import safe_contract_transact, contract, safe_contract_call
from myapp.models import *


def logout_all(request):
    logout(request)
    return redirect('/myapp/login_page/')



def adminhome(request):
    return render(request, 'admin/adminhome.html')

def landingpage(request):
    return render(request, 'landingpage.html')

def login_page(request):
    return render(request,'login.html')

def login_post(request):
    username =request.POST['username']
    password =request.POST['password']
    user=authenticate(request,username=username,password=password)
    if user is not None:
        if user.groups.filter(name='Admin').exists():
            login(request,user)
            messages.success(request,'login successful')
            return redirect('/myapp/adminhome')
        elif user.groups.filter(name='hospital').exists():
            login(request,user)
            messages.success(request,'login successful')
            return redirect('/myapp/hospitalhome/')
        elif user.groups.filter(name='Blood_bank').exists():
            login(request,user)
            messages.success(request,'login successful')
            return redirect('/myapp/bloodbank_home/')
        else:
            messages.success(request,'not a member of any group')
            return redirect('/myapp/login_page')
    else:
        messages.success(request,'invalid username and password')
        return redirect('/myapp/login_page/')



def admin_add_hospital(request):
    return render(request, 'admin/add_hospital.html')


def admin_add_hospital_POST(request):
    name = request.POST['name']
    username = request.POST['username']
    password = request.POST['password']
    email = request.POST['email']
    phone = request.POST['phone']
    district = request.POST['district']
    area = request.POST['area']
    place = request.POST['place']
    latitude = request.POST['latitude']
    longitude = request.POST['longitude']
    photo = request.FILES['photo']

    if User.objects.filter(username=username).exists():
        messages.error(request, "Username already exists")
        return redirect('/myapp/add_hospital/')

    user = User.objects.create(
        username=username,
        password=make_password(password),
        first_name=name,
        email=email
    )
    user.groups.add(Group.objects.get(name="Hospital"))
    user.save()

    fs = FileSystemStorage()
    filename = fs.save(photo.name, photo)

    hospital = Hospital()
    hospital.LOGIN = user
    hospital.name = name
    hospital.email = email
    hospital.phone = phone
    hospital.district = district
    hospital.area = area
    hospital.place = place
    hospital.latitude = latitude
    hospital.longitude = longitude
    hospital.photo = filename
    hospital.save()

    messages.success(request, "Hospital Added Successfully")
    return redirect('/myapp/add_hospital/')

def admin_view_hospital(request):
    c = Hospital.objects.all()
    return render(request, 'admin/view_hospital.html',{'data':c})

def admin_delete_hospital(request,id):
    d =Hospital.objects.get(id=id)
    d.delete()
    return redirect('/myapp/admin_view_hospital/')

def admin_change_pass(request):
    return render(request, 'admin/change_pass.html')

def admin_edit_hospital(request,id):
    a=Hospital.objects.get(id=id)
    return render(request, 'admin/edit_hospital.html',{'i':a})

def admin_edit_hospital_post(request):
    id=request.POST['id']
    email=request.POST['Email']
    name = request.POST['username']
    phone = request.POST['phone']
    place = request.POST['place']
    area = request.POST['area']
    district = request.POST['district']
    latitude = request.POST['latitude']
    longitude = request.POST['longitude']
    v = Hospital.objects.get(id=id)
    if "photo" in request.FILES:
        photo = request.FILES['photo']
        fs = FileSystemStorage()
        img = fs.save(photo.name, photo)
        v.photo = img
        v.save()



    v.id=id
    v.Username=name
    v.phone=phone
    v.email=email
    v.district=district
    v.place=place
    v.area=area
    v.longitude=longitude
    v.latitude=latitude
    v.save()
    return redirect('/myapp/admin_view_hospital/')


def admin_sendreply(request,id):
    c = Complaints.objects.get(id=id)
    return render(request, 'admin/sendreply.html',{'data':c})

def admin_sendreply_post(request):
    reply=request.POST['reply']
    id=request.POST['id']
    c=Complaints.objects.get(id=id)
    c.reply=reply
    c.save()
    return redirect('/myapp/admin_view_complaint/')


def admin_view_bloodbank(request):
    b=Blood_bank.objects.all()
    return render(request, 'admin/view_bloodbank.html',{'data':b})

def admin_view_charity(request):
    c = Charity.objects.all()
    return render(request, 'admin/view_charity.html',{'data':c})

def admin_view_complaint(request):
    c = Complaints.objects.all()
    return render(request, 'admin/view_complaint.html',{'data':c})
def admin_view_complaint_post(request):
    reply = request.POST['reply']
    complaint = request.POST['complaint']
    date = request.POST['date']
    v = Complaints()
    v.complaint = complaint
    v.reply = reply
    v.date=datetime.now()

    v.HOSPITAL = Hospital.objects.get(LOGIN=request.user)
    v.save()
    return redirect('/myapp/admin_view_complaint/')

def admin_view_feedback(request):
    c = Feedback.objects.all()
    return render(request, 'admin/view_feedback.html',{'data':c})
def admin_view_feedback_post(request):
    feedback = request.POST['feedback']
    rating = request.POST['rating']
    date = request.POST['date']
    v = Feedback()
    v.feedback = feedback
    v.rating = rating
    v.date = datetime.now()

    v.HOSPITAL = Hospital.objects.get(LOGIN=request.user)
    v.save()
    return redirect('/myapp/admin_view_complaint/')



def admin_view_user(request):
    return render(request, 'admin/view_user.html')

#********************************hospital****************************8



def hospitalhome(request):
    return render(request, 'hospital/hospitalhome.html')
from django.core.files.storage import FileSystemStorage
from django.shortcuts import render, redirect
from .models import Charity, Hospital

def hospital_add_charity(request):
    return render(request, 'hospital/add_charity.html')


def hospital_add_charity_post(request):
    email = request.POST['email']
    name = request.POST['name']
    phone = request.POST['phone']
    amount = request.POST['amount']

    v = Charity()
    v.email = email
    v.name = name
    v.phone = phone
    v.amount = amount
    v.date = datetime.now().date()
    v.HOSPITAL = Hospital.objects.get(LOGIN=request.user)

    if 'photo' in request.FILES:
        photo = request.FILES['photo']
        fs = FileSystemStorage()
        filename = fs.save(photo.name, photo)
        v.photo = filename

    v.save()
    return redirect('/myapp/hospital_view_charity/')

# -----------------------------------------------------
from datetime import datetime


# ----------------------------------------------------


def hospital_change_pass(request):
    return render(request,'hospital/change_pass.html')
# ---------------------------------------------

def hospital_edit_bloodbank(request,id):
    var=Blood_bank.objects.get(id=id)
    request.session['id']=id
    return render(request,'hospital/edit_bloodbank.html',{'data':var})

# -------------------------------------------------------


# ------------------------------------------------------------

# --------------------------------------------------------------

def hospital_update_profile(request):
    c = Hospital.objects.get(LOGIN=request.user)
    return render(request,'hospital/update_profile.html',{'data':c})



def hospital_update_profile_post(request):
    hid = request.user
    r = Hospital.objects.get(LOGIN=hid)

    r.email = request.POST["email"]
    r.name = request.POST["name"]
    r.phone = request.POST["phone"]
    r.district = request.POST["district"]
    r.area = request.POST["area"]
    r.longitude = request.POST["longitude"]
    r.latitude = request.POST["latitude"]
    r.place = request.POST["place"]

    if 'photo' in request.FILES:
        photo = request.FILES["photo"]
        fs = FileSystemStorage()
        filename = fs.save(photo.name, photo)
        r.photo = filename

    r.save()
    return redirect('/myapp/hospital_view_profile/')


#-------------------------------------------
def hospital_add_bloodbank(request):
    return render(request, 'hospital/add_bloodbank.html')

from django.shortcuts import render, redirect
from django.contrib.auth.models import User, Group
from django.contrib.auth.hashers import make_password
from django.contrib import messages
from .models import Hospital, Blood_bank

def hospital_add_bloodbank(request):
    return render(request, 'hospital/add_bloodbank.html')


def hospital_add_bloodbank_post(request):
    name = request.POST['name']
    phone = request.POST['phone']
    email = request.POST['email']
    location = request.POST['location']
    username = request.POST['username']
    password = request.POST['password']

    if User.objects.filter(username=username).exists():
        messages.error(request, "Username already exists")
        return redirect('/myapp/hospital_add_bloodbank/')

    user = User.objects.create(
        username=username,
        password=make_password(password),
        first_name=name,
        email=email
    )
    user.groups.add(Group.objects.get(name="Blood_Bank"))
    user.save()

    v = Blood_bank()
    v.name = name
    v.phone = phone
    v.email = email
    v.location = location
    v.HOSPITAL = Hospital.objects.get(LOGIN=request.user)
    v.save()

    messages.success(request, "Blood Bank added successfully")
    return redirect('/myapp/hospital_view_bloodbank/')


def hospital_view_bloodbank(request):
    h=Hospital.objects.get(LOGIN=request.user)
    c = Blood_bank.objects.filter(HOSPITAL=h)
    return render(request,'hospital/view_bloodbank.html',{'data':c})

def hospital_delete_bloodbank(request,id):
    b=Blood_bank.objects.get(id=id)
    b.delete()
    return redirect('/myapp/hospital_view_bloodbank/')


def hospital_edit_bloodbank_post(request):
    name = request.POST['name']
    phone = request.POST['phone']
    email = request.POST['email']
    location = request.POST['location']
    v = Blood_bank.objects.get(id=request.session['id'])
    v.name = name
    v.phone = phone
    v.email = email
    v.location = location

    v.save()
    return redirect('/myapp/hospital_view_bloodbank/')

def hospital_edit_bloodbank_get(request):
    return render(request, 'hospital/hospital_edit_bloodbank.html')





def hospital_view_charity(request):
    c = Charity.objects.all()
    return render(request,'hospital/view_charity.html',{'data':c})

def hospital_edit_charity_get(request,id):
    d=Charity.objects.get(id=id)
    return render(request, 'hospital/edit_charity.html', {'data': d})


def hospital_edit_charity_post(request):
    id = request.POST['id']

    v = Charity.objects.get(id=id)

    v.name = request.POST['name']
    v.email = request.POST['email']
    v.phone = request.POST['phone']
    v.amount = request.POST['amount']

    if 'photo' in request.FILES:
        photo = request.FILES['photo']
        fs = FileSystemStorage()
        filename = fs.save(photo.name, photo)
        v.photo = filename

    v.HOSPITAL = Hospital.objects.get(LOGIN=request.user)
    v.save()

    return redirect('/myapp/hospital_view_charity/')


def hospital_delete_charity(request,id):
    d=Charity.objects.get(id=id)
    d.delete()
    return redirect('/myapp/hospital_view_charity/')


def hospital_view_donation(request):
    c = Donation.objects.all()
    return render(request,'hospital/view_donation.html',{'data':c})

# def hospital_edit_donation_get(request):
#     return redirect



def hospital_view_profile(request):
    c = Hospital.objects.filter(LOGIN=request.user)
    return render(request,'hospital/view_profile.html',{'data':c})

def hospital_add_bloodgrp(request, id):
    request.session['id'] = id
    return render(request, 'hospital/add_bloodgrp.html')


def hospital_add_bloodgrp_post(request):
    quantity = request.POST['quantity']
    status = request.POST['status']
    blood_grp = request.POST['blood_grp']

    bank = Blood_bank.objects.get(id=request.session['id'])

    v = Blood_group()
    v.quantity = quantity
    v.status = status
    v.blood_grp = blood_grp
    v.BANK = bank
    v.save()

    return redirect('/myapp/hospital_view_bloodgrp/')

def hospital_view_bloodgrp(request):
    hospital = Hospital.objects.get(LOGIN=request.user)
    blood_groups = Blood_group.objects.filter(BANK__HOSPITAL=hospital)
    return render(request, 'hospital/view_bloodgroup.html', {'data': blood_groups})


def hospital_edit_bloodgrp(request, id):
    data = Blood_group.objects.get(id=id)
    return render(request, 'hospital/edit_bloodgroup.html', {'data': data})


def hospital_edit_bloodgrp_post(request):
    id = request.POST['id']
    quantity = request.POST['quantity']
    status = request.POST['status']
    blood_grp = request.POST['blood_grp']

    v = Blood_group.objects.get(id=id)
    v.quantity = quantity
    v.status = status
    v.blood_grp = blood_grp
    v.save()

    return redirect('/myapp/hospital_view_bloodgrp/')


def hospital_delete_bloodgrp(request, id):
    Blood_group.objects.get(id=id).delete()
    return redirect('/myapp/hospital_view_bloodgrp/')


from django.shortcuts import redirect
from django.contrib import messages
from django.contrib.auth import update_session_auth_hash

def change_password_post(request):
    if request.method == "POST":
        current_pass = request.POST['current_pass']
        new_pass = request.POST['new_pass']
        confirm_pass = request.POST['confirm_pass']

        user = request.user

        if not user.check_password(current_pass):
            messages.error(request, "Current password is incorrect")
            return redirect('/myapp/hospital_change_pass/')

        if new_pass != confirm_pass:
            messages.error(request, "New password and confirm password do not match")
            return redirect('/myapp/hospital_change_pass/')

        user.set_password(new_pass)
        user.save()
        update_session_auth_hash(request, user)

        messages.success(request, "Password changed successfully")
        return redirect('/myapp/login_page/')


from django.shortcuts import render, redirect
from django.contrib import messages
from .models import Organ, Hospital


# ---------------- ADD PAGE ----------------
def hospital_add_organ(request):
    return render(request, 'hospital/add_organ.html')


# ---------------- SAVE ORGAN ----------------
def hospital_add_organ_post(request):
    organ_name = request.POST['organ_name']
    details = request.POST['details']

    v = Organ()
    v.organ_name = organ_name
    v.details = details
    v.HOSPITAL = Hospital.objects.get(LOGIN=request.user)
    from datetime import date
    v.date = date.today()
    v.save()

    messages.success(request, "Organ Added Successfully")
    return redirect('/myapp/hospital_view_organ/')


# ---------------- VIEW ----------------
def hospital_view_organ(request):
    h = Hospital.objects.get(LOGIN=request.user)
    data = Organ.objects.filter(HOSPITAL=h)
    return render(request, 'hospital/view_organ.html', {'data': data})


# ---------------- DELETE ----------------
def hospital_delete_organ(request, id):
    Organ.objects.get(id=id).delete()
    return redirect('/myapp/hospital_view_organ/')


# ---------------- EDIT PAGE ----------------
def hospital_edit_organ_get(request, id):
    request.session['organ_id'] = id
    data = Organ.objects.get(id=id)
    return render(request, 'hospital/edit_organ.html', {'data': data})

def hospital_edit_organ_getss(request, id):
    request.session['organ_id'] = id
    data = Organ.objects.get(id=id)
    return render(request, 'hospital/edit organs details.html', {'data': data})


# ---------------- UPDATE ----------------
def hospital_edit_organ_post(request):
    organ_name = request.POST['organ_name']
    details = request.POST['details']

    v = Organ.objects.get(id=request.session['organ_id'])
    v.organ_name = organ_name
    v.details = details
    v.save()

    messages.success(request, "Organ Updated Successfully")
    return redirect('/myapp/hospital_view_organ/')

from django.shortcuts import render
from .models import Donation, Hospital

def hospital_view_donations(request,id):

    c = Charity.objects.get(id=id)

    donations = Donation.objects.filter(
        CHARITY=c
    )

    return render(request, "hospital/view_donations.html", {
        "data": donations
    })





def hospital_view_organ_requests(request,id):
    hospital = Hospital.objects.get(LOGIN=request.user)

    requests = Oragan_Req.objects.filter(
        ORGAN=id
    )

    return render(request, "hospital/view_organ_requests.html", {"data": requests})

#
# import logging
#
# logger = logging.getLogger(__name__)
#
# def accept_organ_request(request, id):
#
#     req = Oragan_Req.objects.get(id=id)
#     req.status = "Accepted"
#     req.save(update_fields=["status"])
#
#     organ = req.ORGAN
#     user = req.USER
#     hospital_id = organ.HOSPITAL.id
#
#     try:
#         receipt = safe_contract_transact(
#             "addRequest",
#             int(req.id),
#             int(organ.id),
#             int(hospital_id),
#             int(user.id),
#             str(organ.organ_name),
#             str(user.name),
#             str(req.request),
#             str(req.status)
#         )
#
#         logs = contract.events.RequestAdded().process_receipt(receipt)
#
#         if logs:
#             req.blockchain_id = logs[0]["args"]["id"]
#             req.save(update_fields=["blockchain_id"])
#             print("✅ Organ stored on blockchain")
#
#     except Exception as e:
#         logger.error(e)
#
#     return redirect('/myapp/hospital_view_organ/')
#


def reject_organ_request(request, id):
    req = Oragan_Req.objects.get(id=id)

    req.status = "Rejected"
    req.save()

    messages.success(request, "Request Rejected Successfully")
    return redirect('/myapp/hospital_view_organ/')

#########################################################################




def bloodbank_home(request):
    return render(request, 'bloodbank/home.html')


def bloodbank_profile(request):
    bank = Blood_bank.objects.get(LOGIN=request.user)
    return render(request, 'bloodbank/view_profile.html', {'bank': bank})
def bloodbank_update_profile_get(request):
    bank = Blood_bank.objects.get(LOGIN=request.user)
    return render(request, 'bloodbank/edit_profile.html', {'bank': bank})


def bloodbank_update_profile_post(request):
    bank = Blood_bank.objects.get(LOGIN=request.user)
    bank.name = request.POST['name']
    bank.phone = request.POST['phone']
    bank.email = request.POST['email']
    bank.location = request.POST['location']
    bank.save()
    messages.success(request, "Profile updated successfully")
    return redirect('/myapp/bloodbank_profile/')

def bloodbank_change_password(request):
    return render(request, 'bloodbank/change_password.html')

def bloodbank_change_password_post(request):
    current_pass = request.POST['current_pass']
    new_pass = request.POST['new_pass']
    confirm_pass = request.POST['confirm_pass']
    user = request.user

    if not user.check_password(current_pass):
        messages.error(request, "Current password is incorrect")
        return redirect('/myapp/bloodbank_change_password/')

    if new_pass != confirm_pass:
        messages.error(request, "New password and confirm password do not match")
        return redirect('/myapp/bloodbank_change_password/')

    user.set_password(new_pass)
    user.save()
    update_session_auth_hash(request, user)
    messages.success(request, "Password changed successfully")
    return redirect('/myapp/login_page/')



def view_blood_group(request):

    bank_id = request.user
    b=Blood_bank.objects.get(LOGIN=bank_id)
    data = Blood_group.objects.filter(BANK_id=b)

    return render(request, 'BloodBank/view_bloodgrp.html', {'data': data})


from django.shortcuts import render, redirect
from .models import Blood_group

def bloodbank_update_quantity(request, id):
    data = Blood_group.objects.get(id=id)
    return render(request, 'Bloodbank/update_quantity.html', {'data': data})


from django.shortcuts import redirect
from django.contrib import messages

def bloodbank_update_quantity_post(request):
    id = request.POST['id']
    consume_qty = int(request.POST['quantity'])

    obj = Blood_group.objects.get(id=id)

    current_qty = int(obj.quantity)

    if consume_qty > current_qty:
        messages.error(request, "Not enough stock available!")
        return redirect('/myapp/view_blood_group/')

    new_quantity = current_qty - consume_qty
    obj.quantity = str(new_quantity)

    if new_quantity > 0:
        obj.status = "Available"
    else:
        obj.status = "Out of Stock"

    obj.save()

    messages.success(request, "Stock updated successfully!")
    return redirect('/myapp/view_blood_group/')

def view_blood_requests(request):

    bank = Blood_bank.objects.get(LOGIN=request.user)

    data = Req_Blood.objects.filter(
        Blood_grp__BANK=bank
    )

    return render(
        request,
        'Bloodbank/view_blood_requst.html',
        {'data': data}
    )
#
# from django.shortcuts import redirect
#
# def accept_request(request, id):
#     obj = Req_Blood.objects.get(id=id)
#     obj.status = "Accepted"
#     obj.save()
#     return redirect('/myapp/view_blood_requests/')
#

#
# from django.shortcuts import redirect
#
# def accept_request(request, id):
#
#     obj = Req_Blood.objects.get(id=id)
#
#     obj.status = "Accepted"
#     obj.save()
#
#     receipt = safe_contract_transact2(
#         "addBlood",
#         int(obj.Blood_grp.BANK.id),  # bank id
#         int(obj.USER.id),  # ⭐ USER ID ADDED
#         str(obj.Blood_grp),
#         str(obj.Blood_grp.quantity),
#         str(obj.status)
#     )
#
#     logs = blood_contract.events.BloodAdded().process_receipt(receipt)
#
#     if logs:
#         obj.blockchain_id = logs[0]["args"]["id"]
#         obj.save(update_fields=["blockchain_id"])
#         print("✅ Blood stored on blockchain")
#
#     return redirect('/myapp/view_blood_requests/')

def reject_request(request, id):
    obj = Req_Blood.objects.get(id=id)
    obj.status = "Rejected"
    obj.save()
    return redirect('/myapp/view_blood_requests/')




def userregister(request):

    name = request.POST['name']
    email = request.POST['email']
    phone = request.POST['phone']
    place = request.POST['place']
    district = request.POST['district']
    area = request.POST['area']
    blood_grp = request.POST['blood_grp']
    username = request.POST['username']
    password = request.POST['password']

    photo = request.FILES['photo']

    if User.objects.filter(username=username).exists():
        return JsonResponse({"status": False, "message": "username already existing"})

    if User_table.objects.filter(email=email).exists():
        return JsonResponse({"status": False, "message": "email already existing"})

    user = User.objects.create_user(
        username=username,
        email=email,
        password=password
    )

    group = Group.objects.get(name='User')
    user.groups.add(group)

    fs = FileSystemStorage()
    filename = fs.save(photo.name, photo)

    User_table.objects.create(
        name=name,
        photo=filename,
        LOGIN=user,
        email=email,
        phone=phone,
        place=place,
        district=district,
        area=area,
        blood_grp=blood_grp
    )

    return JsonResponse({"status": "ok"})




from django.contrib.auth import authenticate, login
from django.http import JsonResponse

def user_logins(request):
    username = request.POST['username']
    password = request.POST['password']

    user = authenticate(request, username=username, password=password)

    if user is not None:

        if user.groups.filter(name='User').exists():

            login(request, user)

            return JsonResponse({
                "status": "success",
                "user_id": user.id,
            })

        else:
            return JsonResponse({
                "status": "error",
                "message": "Access denied. Not a valid user."
            })

    else:
        return JsonResponse({
            "status": "error",
            "message": "Invalid username or password"
        })


from django.http import JsonResponse
from .models import User_table

def userview_profile(request):

    user_id = request.POST['user_id']

    user = User_table.objects.get(LOGIN_id=user_id)

    return JsonResponse({
        "status": "ok",
        "name": user.name,
        "email": user.email,
        "phone": user.phone,
        "place": user.place,
        "district": user.district,
        "area": user.area,
        "blood_grp": user.blood_grp,
        "photo": request.build_absolute_uri(user.photo.url)
    })




def useredit_profile(request):

    user_id = request.POST['user_id']
    print(user_id)
    user_table = User_table.objects.get(LOGIN_id=user_id)

    user_table.name = request.POST['name']
    user_table.email = request.POST['email']
    user_table.phone = request.POST['phone']
    user_table.place = request.POST['place']
    user_table.district = request.POST['district']
    user_table.area = request.POST['area']
    user_table.blood_grp = request.POST['blood_grp']

    if 'photo' in request.FILES:
        photo = request.FILES['photo']
        fs = FileSystemStorage()
        filename = fs.save(photo.name, photo)
        user_table.photo = filename

    user_table.save()

    return JsonResponse({"status": "ok"})


from django.http import JsonResponse
from .models import Hospital

def user_view_all_hospitals(request):
    hospitals = Hospital.objects.all()

    data = []
    for hospital in hospitals:
        data.append({
            "id": hospital.id,
            "email": hospital.email,
            "name": hospital.name,
            "phone": hospital.phone,
            "place": hospital.place,
            "district": hospital.district,
            "area": hospital.area,
            "photo": hospital.photo.url if hospital.photo else "",
            "latitude": hospital.latitude,
            "longitude": hospital.longitude,
        })

    return JsonResponse({"status": "ok", "hospitals": data})








def user_view_charities(request):
    hospital_id = request.POST['hospital_id']

    charities = Charity.objects.filter(HOSPITAL_id=hospital_id)

    charity_list = []
    for c in charities:
        charity_list.append({
            "id": c.id,
            "name": c.name,
            "email": c.email,
            "phone": c.phone,
            "amount": c.amount,
            "date": str(c.date),
            "photo": c.photo.url if c.photo else "",
        })

    return JsonResponse({"status": "ok", "charities": charity_list})


from django.http import JsonResponse
from myapp.models import Blood_bank

def user_view_bloodbanks(request):
    hospital_id = request.POST['hospital_id']

    bloodbanks = Blood_bank.objects.filter(HOSPITAL_id=hospital_id)

    bloodbank_list = []
    for b in bloodbanks:
        bloodbank_list.append({
            "id": b.id,
            "name": b.name,
            "phone": b.phone,
            "email": b.email,
        })

    return JsonResponse({"status": "ok", "bloodbanks": bloodbank_list})




def user_view_blood_groups(request, bank_id):
    blood_groups = Blood_group.objects.filter(BANK_id=bank_id)

    groups_list = []
    for group in blood_groups:
        groups_list.append({
            "id": group.id,
            "blood_grp": group.blood_grp,
            "quantity": group.quantity,
            "status": group.status,
        })

    return JsonResponse({"status": "ok", "blood_groups": groups_list})


from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from .models import Blood_group, Req_Blood, User_table
import datetime

@csrf_exempt
def user_request_blood(request):
    if request.method == "POST":
        user_id = request.POST['user_id']
        blood_group_id = request.POST['blood_group_id']
        name = request.POST['name']
        email = request.POST['email']
        phone = request.POST['phone']
        request_note = request.POST['request']
        # quantity = request.POST['qty']

        user = User_table.objects.get(LOGIN=user_id)
        blood_group = Blood_group.objects.get(id=blood_group_id)

        Req_Blood.objects.create(
            USER=user,
            Blood_grp=blood_group,
            date=datetime.date.today(),
            name=name,
            email=email,
            phone=phone,
            request=request_note,
            status="Pending"
        )

        return JsonResponse({"status": "ok"})

    else:
        return JsonResponse({"status": "failed", "message": "Invalid request method"})



def user_view_my_blood_requests(request):
    user_id = request.POST['user_id']

    user = User_table.objects.get(LOGIN=user_id)

    requests = Req_Blood.objects.filter(USER=user).order_by('-date')

    request_list = []
    for r in requests:
        request_list.append({
            "id": r.id,
            "blood_group": r.Blood_grp.blood_grp,
            "quantity": r.Blood_grp.quantity,
            "date": r.date.strftime("%Y-%m-%d"),
            "request_note": r.request,
            "status": r.status,
            "name": r.name,
            "email": r.email,
            "phone": r.phone,
        })

    return JsonResponse({"status": "ok", "requests": request_list})

def user_change_password(request):
    if request.method == "POST":
        user_id = request.POST['user_id']
        old_password = request.POST['old_password']
        new_password = request.POST['new_password']

        user = User.objects.filter(id=user_id).first()

        if user is None:
            return JsonResponse({"status": "error", "message": "User not found"})

        if user.check_password(old_password):
            user.set_password(new_password)
            user.save()
            return JsonResponse({"status": "ok", "message": "Password changed successfully"})
        else:
            return JsonResponse({"status": "error", "message": "Old password is incorrect"})

    return JsonResponse({"status": "error", "message": "Invalid request method"})




from django.http import JsonResponse
from django.utils.timezone import now
from .models import Complaints, User_table

def user_send_complaint(request):
    user_id = request.POST['user_id']
    complaint_text = request.POST['complaint']

    user = User_table.objects.get(LOGIN_id=user_id)

    obj = Complaints.objects.create(
        USER=user,
        complaint=complaint_text,
        date=now().date(),
        reply="Pending"
    )

    return JsonResponse({"status": "ok"})



from django.http import JsonResponse
from .models import Complaints

def user_view_complaints(request):
    user_id = request.POST['user_id']

    complaints = Complaints.objects.filter(USER__LOGIN_id=user_id).order_by('-id')

    data = []
    for i in complaints:
        data.append({
            "id": i.id,
            "complaint": i.complaint,
            "date": str(i.date),
            "reply": i.reply
        })

    return JsonResponse({"status": "ok", "data": data})


from django.http import JsonResponse
from django.utils.timezone import now
from .models import Feedback, User_table

def user_send_feedback(request):
    user_id = request.POST['user_id']
    feedback_text = request.POST['feedback']
    rating = request.POST['rating']

    user = User_table.objects.get(LOGIN_id=user_id)

    Feedback.objects.create(
        USER=user,
        feedback=feedback_text,
        rating=rating,
        date=now().date()
    )

    return JsonResponse({"status": "ok"})

from django.http import JsonResponse
from django.utils.timezone import now
from .models import Donation, User_table, Charity

def save_donation(request):
    user_id = request.POST['user_id']
    charity_id = request.POST['charity_id']
    amount = request.POST['amount']

    donate_amount = int(amount)

    user = User_table.objects.get(LOGIN_id=user_id)
    charity = Charity.objects.get(id=charity_id)

    current_amount = int(charity.amount)

    if donate_amount > current_amount:
        return JsonResponse({
            "status": "error",
            "message": "Donation exceeds remaining amount"
        })

    Donation.objects.create(
        USER=user,
        CHARITY=charity,
        amount=donate_amount,
        date=now().date()
    )

    charity.amount = str(current_amount - donate_amount)
    charity.save()

    return JsonResponse({
        "status": "ok",
        "remaining_amount": charity.amount
    })


from django.http import JsonResponse
from .models import Donation

def user_view_donations(request):
    user_id = request.POST['user_id']

    donations = Donation.objects.filter(USER__LOGIN_id=user_id).select_related("CHARITY")

    data = []
    for d in donations:
        data.append({
            "charity_name": d.CHARITY.name,
            "amount": d.amount,
            "date": d.date,
            "charity_id": d.CHARITY.id
        })

    return JsonResponse({
        "status": "ok",
        "donations": data
    })




from django.http import JsonResponse
from .models import Organ

def user_view_organs(request, hospital_id):
    organs = Organ.objects.filter(HOSPITAL_id=hospital_id)

    data = []
    for o in organs:
        data.append({
            "id": o.id,
            "organ_name": o.organ_name,
            "details": o.details,
            "date": o.date
        })

    return JsonResponse({"status": "ok", "organs": data})


from datetime import date

def send_organ_request(request):
    organ_id = request.GET["organ_id"]
    user_id = request.GET["user_id"]
    message = request.GET["request"]
    user = User_table.objects.get(LOGIN_id=int(user_id))
    req = Oragan_Req()
    req.USER_id = user.id
    req.ORGAN_id = organ_id
    req.date = date.today()
    req.status = "Pending"
    req.request = message
    req.save()

    return JsonResponse({"status": "ok"})




from django.http import JsonResponse
from myapp.models import User_table, Req_Blood
from .blockchain import safe_contract_call

def user_view_blood_from_blockchain(request):

    user_id = request.POST.get("lid")
    if not user_id:
        return JsonResponse({"status": "error", "message": "User id missing"})

    try:
        u = User_table.objects.get(LOGIN=user_id)
    except User_table.DoesNotExist:
        return JsonResponse({"status": "error", "message": "User not found"})

    result = []

    # 1️⃣ Get total blood requests stored on blockchain
    count = safe_contract_call("bloodRequestCount")

    if count is None or count == 0:
        return JsonResponse({"status": "ok", "data": []})

    # 2️⃣ Loop through all stored blood requests
    for i in range(count):

        data = safe_contract_call("bloodRequests", i)

        if data:
            blockchain_id = data[0]
            bank_id = data[1]
            user_id_chain = data[2]
            blood_group_value = data[3]
            quantity = data[4]
            status = data[5]

            # 3️⃣ Filter by logged-in user
            if int(user_id_chain) == int(u.id):

                # 4️⃣ Fetch actual blood group name from Django model
                try:
                    req_blood = Req_Blood.objects.get(blockchain_id=blockchain_id)
                    blood_name = req_blood.Blood_grp.blood_grp  # Get blood group name
                except Req_Blood.DoesNotExist:
                    blood_name = blood_group_value  # fallback to stored value

                result.append({
                    "blockchain_id": blockchain_id,
                    "bank_id": bank_id,
                    "user_id": user_id_chain,
                    "blood_group": blood_name,   # ← updated
                    "quantity": quantity,
                    "status": status
                })

    return JsonResponse({"status": "ok", "data": result})




from django.http import JsonResponse
from myapp.models import User_table
from .blockchain import safe_contract_call

# def user_view_organ_from_blockchain(request):
#     user_id = request.POST.get("lid")
#     if not user_id:
#         return JsonResponse({"status": "error", "message": "User id missing"})
#
#     # try:
#     u = User_table.objects.get(LOGIN=user_id)
#     # except User_table.DoesNotExist:
#     #     return JsonResponse({"status": "error", "message": "User not found"})
#
#     result = []
#
#     # 1️⃣ Get total organ requests stored on blockchain
#     count = safe_contract_call("organRequestCount")
#     if count is None or count == 0:
#         return JsonResponse({"status": "ok", "data": []})
#
#     # 2️⃣ Loop through all stored organ requests
#     for i in range(count):
#         data = safe_contract_call("organRequests", i)
#         if data:
#             blockchain_id = data[0]
#             organ_id = data[1]
#             hospital_id = data[2]
#             user_id_chain = data[3]  # blockchain user ID
#             organ_name = data[4]
#             user_name = data[5]
#             request_detail = data[6]
#             status = data[7]
#
#             # 3️⃣ Only include requests for this logged-in user
#             if int(user_id_chain) == int(u.id):
#                 result.append({
#                     "blockchain_id": blockchain_id,
#                     "organ_id": organ_id,
#                     "hospital_id": hospital_id,
#                     "user_id": user_id_chain,
#                     "organ_name": organ_name,
#                     "user_name": user_name,
#                     "request_detail": request_detail,
#                     "status": status
#                 })
#
#     return JsonResponse({"status": "ok", "data": result})




#
# def user_view_blood_from_blockchain(request):
#
#     user_id = request.POST.get("lid")
#     if not user_id:
#         return JsonResponse({"status": "error", "message": "User id missing"})
#
#     try:
#         u = User_table.objects.get(LOGIN=user_id)
#     except User_table.DoesNotExist:
#         return JsonResponse({"status": "error", "message": "User not found"})
#
#     result = []
#
#     # 1️⃣ Get total blood requests stored on blockchain
#     count = safe_contract_call("bloodRequestCount")
#
#     if count is None or count == 0:
#         return JsonResponse({"status": "ok", "data": []})
#
#     # 2️⃣ Loop through all stored blood requests
#     for i in range(count):
#
#         data = safe_contract_call("bloodRequests", i)
#
#         if data:
#             blockchain_id = data[0]
#             bank_id = data[1]
#             user_id_chain = data[2]
#             blood_group = data[3]
#             quantity = data[4]
#             status = data[5]
#
#             # 3️⃣ Filter by logged-in user
#             if int(user_id_chain) == int(u.id):
#                 result.append({
#                     "blockchain_id": blockchain_id,
#                     "bank_id": bank_id,
#                     "user_id": user_id_chain,
#                     "blood_group": blood_group,
#                     "quantity": quantity,
#                     "status": status
#                 })
#
#     return JsonResponse({"status": "ok", "data": result})


def user_view_organ_from_blockchain(request):
    user_id = request.POST.get("lid")
    if not user_id:
        return JsonResponse({"status": "error", "message": "User id missing"})

    try:
        u = User_table.objects.get(LOGIN=user_id)
    except User_table.DoesNotExist:
        return JsonResponse({"status": "error", "message": "User not found"})

    result = []

    # Get total organ requests stored on blockchain
    count = safe_contract_call("organRequestCount")

    print(f"🔍 Total organ requests in blockchain: {count}")

    if count is None or count == 0:
        return JsonResponse({"status": "ok", "data": []})

    # Since we can't iterate by index, we need to know the possible IDs
    # Get all blockchain_ids from Django for this user
    user_blockchain_ids = Oragan_Req.objects.filter(
        USER=u
    ).values_list('blockchain_id', flat=True)

    # Also get from Req_Blood if needed
    # blood_blockchain_ids = Req_Blood.objects.filter(USER=u).values_list('blockchain_id', flat=True)

    # Try each blockchain_id
    for blockchain_id in user_blockchain_ids:
        if blockchain_id:  # Skip None values
            try:
                data = safe_contract_call("organRequests", blockchain_id)
                print(f"🔍 Data for ID {blockchain_id}: {data}")

                if data and len(data) >= 8:
                    # Verify it's the correct user (double-check)
                    if int(data[3]) == int(u.id):
                        result.append({
                            "blockchain_id": data[0],
                            "organ_id": data[1],
                            "hospital_id": data[2],
                            "user_id": data[3],
                            "organ_name": data[4],
                            "user_name": data[5],
                            "request_detail": data[6],
                            "status": data[7]
                        })
            except Exception as e:
                print(f"❌ Error with ID {blockchain_id}: {e}")
                continue

    print(f"✅ Found {len(result)} organ requests for user {u.id}")
    return JsonResponse({"status": "ok", "data": result})
#
# def user_view_blood_from_blockchain(request):
#     user_id = request.POST.get("lid")
#     if not user_id:
#         return JsonResponse({"status": "error", "message": "User id missing"})
#
#     try:
#         u = User_table.objects.get(LOGIN=user_id)
#     except User_table.DoesNotExist:
#         return JsonResponse({"status": "error", "message": "User not found"})
#
#     result = []
#
#     # 1️⃣ Get total blood requests stored on blockchain
#     count = safe_contract_call("bloodRequestCount")
#
#     print(f"🔍 Total blood requests in blockchain: {count}")
#
#     if count is None or count == 0:
#         return JsonResponse({"status": "ok", "data": [], "message": "No blood requests found in blockchain"})
#
#     # 2️⃣ Loop through all stored blood requests
#     for i in range(count):
#         try:
#             data = safe_contract_call("bloodRequests", i)
#             print(f"🔍 Blood data at index {i}: {data}")
#
#             if data and len(data) >= 6:
#                 blockchain_id = data[0]
#                 bank_id = data[1]
#                 user_id_chain = data[2]
#                 blood_group_value = data[3]
#                 quantity = data[4]
#                 status = data[5]
#
#                 print(f"🔍 Comparing blood - Chain user: {user_id_chain}, Current user: {u.id}")
#
#                 # 3️⃣ Filter by logged-in user
#                 if int(user_id_chain) == int(u.id):
#                     # 4️⃣ Fetch actual blood group name from Django model
#                     try:
#                         req_blood = Req_Blood.objects.get(blockchain_id=blockchain_id)
#                         blood_name = req_blood.Blood_grp.blood_grp  # Get blood group name
#                         bank_name = req_blood.Blood_grp.BANK.name if req_blood.Blood_grp.BANK else "Unknown"
#                     except Req_Blood.DoesNotExist:
#                         blood_name = blood_group_value  # fallback to stored value
#                         bank_name = "Unknown"
#                         print(f"⚠️ No DB record found for blood blockchain_id: {blockchain_id}")
#
#                     result.append({
#                         "blockchain_id": blockchain_id,
#                         "bank_id": bank_id,
#                         "bank_name": bank_name,
#                         "user_id": user_id_chain,
#                         "blood_group": blood_name,
#                         "quantity": quantity,
#                         "status": status
#                     })
#         except Exception as e:
#             print(f"❌ Error processing blood index {i}: {e}")
#             continue
#
#     print(f"✅ Found {len(result)} blood requests for user {u.id}")
#     return JsonResponse({"status": "ok", "data": result})
#


import logging
from django.shortcuts import redirect
from django.contrib import messages
from .models import Oragan_Req, Req_Blood
from .blockchain import safe_contract_transact, contract

logger = logging.getLogger(__name__)

# ==========================================================
# ACCEPT ORGAN REQUEST → STORE ON BLOCKCHAIN
# ==========================================================
def accept_organ_request(request, id):
    try:
        req = Oragan_Req.objects.get(id=id)
        print(f"🔍 Processing organ request ID: {id}")
        print(f"🔍 Request data: {req.__dict__}")

        # Update status in DB
        req.status = "Accepted"
        req.save(update_fields=["status"])

        organ = req.ORGAN
        user = req.USER
        hospital_id = organ.HOSPITAL.id

        print(f"🔍 Storing on blockchain - req.id: {req.id}, organ.id: {organ.id}, hospital_id: {hospital_id}, user.id: {user.id}")
        print(f"🔍 organ_name: {organ.organ_name}, user.name: {user.name}, request: {req.request}, status: {req.status}")

        # Send to Blockchain
        receipt = safe_contract_transact(
            "addRequest",
            int(req.id),
            int(organ.id),
            int(hospital_id),
            int(user.id),
            str(organ.organ_name),
            str(user.name),
            str(req.request),
            str(req.status)
        )

        print(f"🔍 Transaction receipt: {receipt}")

        # Read Event Log
        if receipt and receipt.logs:
            logs = contract.events.RequestAdded().process_receipt(receipt)
            print(f"🔍 Event logs: {logs}")

            if logs:
                blockchain_id = logs[0]["args"]["id"]
                req.blockchain_id = blockchain_id
                req.save(update_fields=["blockchain_id"])
                print(f"✅ Organ request stored on blockchain with ID: {blockchain_id}")
                messages.success(request, f"Organ request accepted and stored on blockchain with ID: {blockchain_id}")
            else:
                print("⚠️ No event logs found in receipt")
                messages.warning(request, "Request accepted but blockchain ID not captured")
        else:
            print("⚠️ No logs in receipt")
            messages.warning(request, "Transaction completed but no event logs found")

    except Exception as e:
        print(f"❌ Organ Blockchain Error: {e}")
        logger.error(f"Organ Blockchain Error: {e}")
        messages.error(request, f"Error storing on blockchain: {str(e)}")

    return redirect('/myapp/hospital_view_organ/')








# import logging
# from django.shortcuts import redirect
# from .models import Oragan_Req, Req_Blood
#
# logger = logging.getLogger(__name__)
#
#
# # ==========================================================
# # ACCEPT ORGAN REQUEST → STORE ON BLOCKCHAIN
# # ==========================================================
# def accept_organ_request(request, id):
#
#     try:
#         req = Oragan_Req.objects.get(id=id)
#
#         # Update status in DB
#         req.status = "Accepted"
#         req.save(update_fields=["status"])
#
#         organ = req.ORGAN
#         user = req.USER
#         hospital_id = organ.HOSPITAL.id
#
#         # Send to Blockchain
#         receipt = safe_contract_transact(
#             "addRequest",
#             int(req.id),
#             int(organ.id),
#             int(hospital_id),
#             int(user.id),
#             str(organ.organ_name),
#             str(user.name),
#             str(req.request),
#             str(req.status)
#         )
#
#         # Read Event Log
#         logs = contract.events.RequestAdded().process_receipt(receipt)
#
#         if logs:
#             blockchain_id = logs[0]["args"]["id"]
#             req.blockchain_id = blockchain_id
#             req.save(update_fields=["blockchain_id"])
#             print("✅ Organ request stored on blockchain")
#
#     except Exception as e:
#         logger.error(f"Organ Blockchain Error: {e}")
#
#     return redirect('/myapp/hospital_view_organ/')


# ==========================================================
# ACCEPT BLOOD REQUEST → STORE ON BLOCKCHAIN
# ==========================================================
def accept_request(request, id):

    try:
        obj = Req_Blood.objects.get(id=id)

        # Update status in DB
        obj.status = "Accepted"
        obj.save(update_fields=["status"])

        # Send to Blockchain
        receipt = safe_contract_transact(
            "addBlood",
            int(obj.Blood_grp.BANK.id),
            int(obj.USER.id),
            str(obj.Blood_grp),
            str(obj.Blood_grp.quantity),
            str(obj.status)
        )

        # Read Event Log
        logs = contract.events.BloodAdded().process_receipt(receipt)

        if logs:
            blockchain_id = logs[0]["args"]["id"]
            obj.blockchain_id = blockchain_id
            obj.save(update_fields=["blockchain_id"])
            print("✅ Blood request stored on blockchain")

    except Exception as e:
        logger.error(f"Blood Blockchain Error: {e}")

    return redirect('/myapp/view_blood_requests/')