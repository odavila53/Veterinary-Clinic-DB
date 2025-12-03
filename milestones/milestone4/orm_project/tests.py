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
"""
Example usage with sample models.
You should **delete** this sample code and write your own tests using the models you create.
Make sure to test all major models and relationships defined in your project’s database schema.
"""

# Creating records
print("=" * 60)
print("Test: Creating Records")
print("=" * 60)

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

# Create registered User
registered_user1 = Registered_User(
    user_id = user1.user_id,
    address_id = address1.address_id,
    first_name = "Billy",
    last_name = "Cox",
    email = "billycox375@example.com",
    registeration_date = "2024-01-17"
)
registered_user1.save()
print(f"Created Registered User: {registered_user1.first_name} {registered_user1.last_name} {registered_user1}")

# Create Species and Breed
species1 = Species(common_name="Dog")
species1.save()
print(f"Created Species: {species1.common_name}")

breed1 = Breed(species_id=species1.species_id, breed_name="Golden Retriever")
breed1.save()
print(f"Created Breed: {breed1.breed_name}")

# Create Pet Owner (Does depend on registered user)
owner1 = Pet_Owner(owner_id=registered_user1.user_id)
owner1.save()
print(f"Create Pet Owner: owner_id={owner1.owner_id}")

# Create Pets
pet1 = Pet(
    owner_id = owner1.owner_id,
    breed_id = breed1.breed_id,
    name = "Muffin",
    birth_date = "2020-05-10",
    gender = "Male",
    age = 4
)
pet1.save()
print(f"Created Pet: {pet1.name}, age={pet1.age}")

pet2 = Pet(
    owner_id = owner1.owner_id,
    breed_id = breed1.breed_id,
    name = "Lucky",
    birth_date = "2018-03-20",
    gender = "Male",
    age = 6
)
pet2.save()
print(f"Created Pet: {pet2.name}, age={pet2.age}")

# Create Appointment
appointment1 = Appointment(
    pet_id = pet1.pet_id,
    appointment_type = "Checkup",
    scheduled_date = "2024-12-15",
    status = "scheduled",
    scheduled_duration_min = 30
)
appointment1.save()
print(f"Created Appointment: {appointment1.appointment_type} for pet_id={appointment1.pet_id}")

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
if vet.is_license_valid == 'active':
    print(f"License is Valid")
else:
    print(f"License is not valid")