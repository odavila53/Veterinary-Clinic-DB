# test.py
#
# This file is meant for testing the functionality of the models you define in models.py.
# Use it as a sandbox to manually verify that your model classes and their methods work correctly.
#
# Suggested tests include:
#   - Creating, updating, and deleting records
#   - Querying and retrieving data
#   - Retrieving data using filters such as having and where
#   - Applying group_by and order_by for data retrieved
#   - Testing relationships between models (e.g., foreign keys, joins)
#   - OPTIONAL AND EXTRA CREDIT ONLY: test your migrations properly
#
# Guidelines:
#   - Import your model classes from models.py
#   - Use the database connector provided (e.g., from db.py) to connect to your test database
#   - Clean up test data between runs if needed
#
# NOTE: This is not a formal unit test file. You are encouraged to add and run meaningful tests
# here as you build your ORM functionality.

# from milestones.milestone4.orm_project.models.models import *
# from milestones.milestone4.orm_project.orm.dbconnectors import MySQL
# Getting import errors
from models.models import *
from orm.dbconnectors import MySQL
import random
import sys
import os
import mysql.connector
import datetime

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from models.models import User, Pet
from orm.dbconnectors import MySQL
"""
Example usage with sample models.
You should **delete** this sample code and write your own tests using the models you create.
Make sure to test all major models and relationships defined in your project’s database schema.
"""
# TESTING AI_SCHEMA
try:
    # Trying to test tables that match
    from models.models import *
except ImportError:
    try:
        # Error
        from models.model import User, Pet, Species, Appointment, Breed
    except ImportError:
        print(f"ERROR: Could not find 'models.py' or 'model.py'")
        sys.exit(1)

from orm.dbconnectors import MySQL

# Creating records
print("=" * 60)
print("Test: Creating Records")
print("=" * 60)

conn, cursor = MySQL.get_instance()
try:
    cursor.execute("SET FOREIGN_KEY_CHECKS = 0")
    tables = [
        'diagnosis', 'medical_record', 'appointment', 'pet',
        'pet_owner', 'veterinarian', 'registered_user',
        'breed', 'species', 'address', 'user'
    ]

    for table in tables:
        try:
            cursor.execute(f"DELETE FROM {table}")
            print(f"   CLEANED: {table}")
        except Exception as e:
            print(f"   Count not clean {table}: {e}")

    cursor.execute("SET FOREIGN_KEY_CHECKS = 1")
    conn.commit()
    print("Cleanup complete!\n")
except Exception as e:
    print(f"Cleanup failed: {e}")
finally:
    cursor.close()
    conn.close()

# Create Users
user1 = User(tracking_id = 1001)
user1.save()
print(f"Created User: user_id={user1.user_id}, tracking_id={user1.tracking_id}")

user2 = User(tracking_id=1002)
user2.save()
print(f"Created User: user_id={user2.user_id}, tracking_id={user2.tracking_id}")

# Create Addresses
address1 = Address(street="123 Main St", city="San Francisco", state="CA")
address1.save()
print(f"Created Address: address_id={address1.address_id}, city={address1.city}")

unique_id = random.randint(1000, 9999)
# Create registered User
registered_user1 = Registered_User(
    user_id = user1.user_id,
    address_id = address1.address_id,
    first_name = "Billy",
    last_name = "Cox",
    email = f"billycox{unique_id}@example.com",
    registeration_date = "2024-01-17"
)
registered_user1.save()
print(f"Created Registered User: {registered_user1.first_name} {registered_user1.last_name} {registered_user1}")
print(f"DEBUG: registered_user1.user_id = {registered_user1.user_id}")  # Add this line


# Create Species and Breed
species1 = Species(common_name="Dog")
species1.save()
print(f"Created Species: {species1.common_name}")

breed1 = Breed(species_id=species1.species_id, breed_name="Golden Retriever")
breed1.save()
print(f"Created Breed: {breed1.breed_name}")

# Create Pet Owner (Does depend on registered user)
owner1 = Pet_Owner(owner_id=registered_user1.user_id)
print(f"DEBUG: owner_id being used = {registered_user1.user_id}")  # Add this line
owner1.save()
print(f"Created Pet Owner: owner_id={owner1.owner_id}")

# Create Pets
pet1 = Pet(
    owner_id = owner1.owner_id,
    breed_id = breed1.breed_id,
    name = "Muffin",
    birth_date = "2020-05-10",
    gender = "M",
    age = 4
)
pet1.save()
print(f"Created Pet: pet_id={pet1.pet_id}, name={pet1.name} age={pet1.age}")

pet2 = Pet(
    owner_id = owner1.owner_id,
    breed_id = breed1.breed_id,
    name = "Lucky",
    birth_date = "2018-03-20",
    gender = "M",
    age = 6
)
pet2.save()
print(f"Created Pet: pet_id={pet2.pet_id}, name={pet2.name}, age={pet2.age}")

# Create Appointment
appointment1 = Appointment(
    pet_id = pet1.pet_id,
    appointment_type = "Checkup",
    scheduled_date = "2024-12-15 10:00:00",
    status = "scheduled",
    scheduled_duration_min = 30
)
appointment1.save()
print(f"Created Appointment: appointment_id={appointment1.appointment_id}, type={appointment1.appointment_type}")

# Create Medical Record
record1 = Medical_Record(
    pet_id = pet1.pet_id,
    visit_date = "2024-11-01",
    visit_notes = "Broken Leg. Applied cast"
)
record1.save()
print(f"Created Medical Record: record_id={record1.record_id}")

# Create Diagnosis
diagnosis1 = Diagnosis(
    record_id = record1.record_id,
    diagnosis_name = "Broken leg",
    severity_level = "Mild",
    is_cross_transmissible = False
)
diagnosis1.save()
print(f"Created Diagnosis: {diagnosis1.diagnosis_name}")

# Create a Veterinarian
vet_user = User(tracking_id=6789)
vet_user.save()

vet_registered = Registered_User(
    user_id = vet_user.user_id,
    address_id = address1.address_id,
    first_name = "Dr. Sarah",
    last_name = "Johnson",
    email = "dr.sarah@vetclinic.com",
    registration_date = "2020-01-01"
)
vet_registered.save()
vet = Veterinarian(
    user_id = vet_user.user_id,
    license_number = "VET-99999",
    license_expire = "2028-12-31",
    years_exp = 15,
    license_status = "active"
)
vet.save()

# Update Records Test

# Update Pet's Age
print(f"Last recorded age: {pet1.name}'s age = {pet1.age}")
pet1.age = 5
pet1.save()
print(f"Updated {pet1.name}'s age = {pet1.age}")


# Update Appointment Status
print(f"Last Recorded Appointment Status: Appointment Status = {appointment1.status}")
appointment1.status = "confirmed"
appointment1.save()
print(f"Updated Status: Appointment Status = {appointment1.status}")

# Update registered user email
print(f"Last Recorded Email: Email = {registered_user1.email}")
registered_user1.email = "BillyCox980@example.com"
registered_user1.save()
print(f"Updated Email: Email = {registered_user1.email}")

# Querying and Retrieving Data

# Get a single record by its ID
    # Something like: SELECT * FROM Pets WHERE pet_id = 1
retrieved_pet = Pet.get('pets', pet1.pet_id)
if retrieved_pet:
    print(f"Retrieved Pet: {retrieved_pet.name}, age={retrieved_pet.age}")

# Get ALL records
    # Should be: SELECT * FROM Pets
all_pet_records = Pet.all()
print(f"Total Pets: {len(all_pet_records)}")
for pet in all_pet_records:
    print(f"    {pet.name}, age={pet.age}, gender={pet.gender}")

# Query with filters (SELECT * FROM Pets WHERE owner_id = 1)
owner_pets = Pet.query(owner_id=owner1.owner_id)
print(f"Pets beloning to owner {owner1.owner_id}:")
for pet in owner_pets:
    print(f"{pet.name}")

# Test using WHERE filter
where1 = Pet.where(name="Muffin", gender="Male")
print(f"WHERE filter: {where1}")

where2 = Appointment.where(status="scheduled")
print(f"WHERE filter: {where2}")

where3 = Pet.where(age=5)
print(f"WHERE filter: {where3}")

# Test using HAVING filter
having1 = Pet.having(count=2)
print(f"HAVING filter: {having1}")

having2 = Billing_Record.having(total=100)
print(f"HAVING filter: {having2}")

# Test using GROUP BY filter
group1 = Pet.group_by('owner_id', 'gender')
print(f"GROUP BY filter: {group1}")

group2 = Pet.group_by('gender')
print(f"GROUP BY filter: {group2}")

group3 = Appointment.group_by('status', 'appointment_type')
print(f"GROUP BY filter: {group3}")

# Testing Relationships (FK)
print(f"Pet '{pet1.name}' belongs to owner_id: {pet1.owner_id}")
print(f"Medical Record {record1.record_id} is for pet_id: {record1.pet_id}")
print(f"Diagnosis '{diagnosis1.diagnosis_name}' is for record_id: {diagnosis1.record_id}")

# Pet.is_senior()
for pet in Pet.all():
    result = pet.is_senior(7)
    status = "Senior" if result else "Not Senior"
    print(f"{pet.name} (age {pet.age}): {status}")

# is_license_valid()?
print(f"Is license valid? {vet.is_license_valid()}")
if vet.is_license_valid():
    print(f"License is Valid")
else:
    print(f"License is not valid")

pet_to_delete = Pet(
    owner_id=owner1.owner_id,
    breed_id=breed1.breed_id,
    name="DeleteMe",
    birth_date="2022-01-01",
    gender="F",
    age=2
)

where1 = Pet.where(name="Muffin", gender="M")
print(f"Pet.where(name='Muffin', gender='M'): {where1}")

# ai_schema TESTING (I don't think this is correct)
# Check if the AI used the same table name (wrong logic)
def run_ai_schema(label):
    print(f"TESTING: {label}")

    try:
        conn, cursor = MySQL.get_instance()
        print(f"Connect to: {conn.database}")
    except Exception as e:
        print(f"Connection Failed: {e}")
        return
    
    # Testing Potential Table name mismatch (User)
    print(f"Test 1: User.all()")
    try:
        users = User.all()
        print(f"Success! Found {len(users)} users")
    except Exception as e:
        print(f"FAILED! Error: {e}")

    # Testing Species Column
    print(f"Test 2: Species.save()")
    try:
        s = Species(common_name="TestSpecies_" + str(random.randint(1, 999)))
        s.save()
        print(f"SUCCESS! Created Species ID: {s.species_id}")
    except Exception as e:
        print(f"FAILED! Error: {e}")

    # Testing Pet Table
    print(f"Testing Pet.save()")
    try:
        p = Pet(
            owner_id=1,
            name="Biscuit",
            birth_date=datetime.date(2023,1,1),
            gender="F",
            age=1,
            breed_id=1
        )
        p.save()
        print(f"SUCCESS! Created Pet ID: {p.pet_id}")
    except Exception as e:
        print(f"FAILED! Error: {e}")

    # Testing Appointment Table
    print("Test 4: Appointment.save()")
    try:
        a = Appointment(
            pet_id=1,
            scheduled_datetime=datetime.datetime.now(),
            status="scheduled"
        )
        a.save()
        print(f"SUCCESS! Created Appointment ID: {a.appointment_id}")
    except Exception as e:
        print(f"FAILED! Error: {e}")

print(f"TESTING BOTH DB")

MySQL.switch_database('veterinary_clinic')
run_ai_schema("Original DB")

MySQL.switch_database('veterinary_clinic_ai')
run_ai_schema("AI DB")
