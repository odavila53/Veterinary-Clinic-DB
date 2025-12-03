# models.py
#
# This file is where you define your ORM models. Models represent tables in the database,
# and each instance of a model corresponds to a row in that table.
#
# Models should inherit from the `Base` class, which provides methods for interacting with the database,
# such as saving records, querying, and deleting.
#
# In this file, you will:
#   - Define your own models, from your database schema in this project, by subclassing the `Base` class.
#   - Use `Column` objects to define columns and their types (e.g., `Integer`, `String`).
#   - Add attributes to each model class to represent columns in the corresponding database table.
#   - Define additional methods in the models as necessary for specific functionality (e.g., custom queries,
#     business logic, etc.).
#
#
# Students should implement their own models, specifying the columns using `Column` and selecting the appropriate
# `types` for each column, such as `Integer`, `String`, `Boolean`, etc.
#
# Below you can find two models examples that demonstrate the usage of the base class

from milestones.milestone4.orm_project.orm.columns import Column
from milestones.milestone4.orm_project.orm.datatypes import Integer, String, Boolean, Date, Float
from milestones.milestone4.orm_project.orm.base import Base

class User(Base):
    #  Base table for all users in the system
    user_id = Column(Integer, primary_key=True, auto_increment=True)
    tracking_id = Column(Integer, nullable=True)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.user_id = kwargs.get('user_id')
        self.tracking_id = kwargs.get('tracking_id')
        # Gonna figure out why its this way
        self.foreign_keys = []

    @classmethod
    def descriptor(cls):
        return "User"

class User_Phone(Base):
    # Stores multiple phone numbers for users (composite PK)
    # Perhaps I'll make a method that handles the FK, for now it will just be a string of what's its referencing
    user_id = Column(Integer, primary_key=True, foreign_key="User(user_id)", on_delete="CASCADE")
    phone_number = Column(String, primary_key=True)
    phone_type = Column(String, default="mobile")

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.user_id = kwargs.get('user_id')
        self.phone_number = kwargs.get('phone_number')
        self.phone_number = kwargs.get('phone_type', 'mobile')
        self.foreign_keys = []

    def descriptor(cls):
        return "User_Phone"

class Address(Base):
    address_id = Column(Integer, primary_key=True, auto_increment=True)
    street = Column(String)
    city = Column(String)
    state = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.address_id = kwargs.get('address_id')
        self.street = kwargs.get('street')
        self.city = kwargs.get('city')
        self.state = kwargs.get('state')
        self.foreign_keys = []

    def descriptor(cls):
        return "Address"

class Registered_User(Base):
    user_id = Column(Integer, primary_key=True, foreign_key="User(user_id)", on_delete="CASCADE")
    address_id = Column(Integer, foreign_key="Address(address_id)")
    first_name = Column(String)
    last_name = Column(String)
    email = Column(String, unique=True)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.user_id = kwargs.get('user_id')
        self.address_id = kwargs.get('address_id')
        self.first_name = kwargs.get('first_name')
        self.last_name = kwargs.get('last_name')
        self.email = kwargs.get('email')
        self.foreign_keys = []

    def descriptor(cls):
        return "Registered_User"

class Veterinarian(Base):
    # Specific roles for Vets
    user_id = Column(Integer, primary_key=True, foreign_key="Registered_User(user_id)", on_delete="CASCADE")
    license_number = Column(String)
    license_expire = Column(Date)
    years_exp = Column(Integer)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.user_id = kwargs.get('user_id')
        self.license_number = kwargs.get('license_number')
        self.license_expire = kwargs.get('license_expire')
        self.years_exp = kwargs.get('years_exp')
        self.foreign_keys = []

    def descriptor(cls):
        return "Veterinarian"

class Account(Base):
    account_id = Column(Integer, primary_key=True, auto_increment=True)
    user_id = Column(Integer, foreign_key="User(user_id)", on_delete="CASCADE")
    # Table has DateTime, will figure out how to add that
    last_login = Column(Date)
    activation_status = Column(String, default="inactive")

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.account_id = kwargs.get('account_id')
        self.user_id = kwargs.get('user_id')
        self.last_login = kwargs.get('last_login')
        self.activation_status = kwargs.get('activation_status')
        self.foreign_keys = []

    def descriptor(cls):
        return "Account"

class Role(Base):
    role_id = Column(Integer, primary_key=True, auto_increment=True)
    role_type = Column(String)
    tracking_id = Column(Integer)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.role_id = kwargs.get('role_id')
        self.role_type = kwargs.get('role_type')
        self.tracking_id = kwargs.get('tracking_id')
        self.foreign_keys = []


    def descriptor(cls):
        return "Role"

class Permission(Base):
    permission_id = Column(Integer, primary_key=True, auto_increment=True)
    permission_name = Column(String, unique=True)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.permission_id = kwargs.get('permission_id')
        self.permission_name = kwargs.get('permission_name')
        self.foreign_keys = []

    def descriptor(cls):
        return "Permission"

class Role_Permission(Base):
    role_id = Column(Integer, primary_key=True, foreign_key="Role(role_id)", on_delete="CASCADE")
    permission_id = Column(Integer, primary_key=True, foreign_key="Permission(permission_id", on_delete="CASCADE")

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.role_id = kwargs.get('role_id')
        self.permission_id = kwargs.get('permission_id')
        self.foreign_keys = []

    def descriptor(cls):
        return "Role_Permission"

class User_Role(Base):
    user_id = Column(Integer, primary_key=True, foreign_key="User(user_id)", on_delete="CASCADE")
    role_id = Column(Integer, primary_key=True, foreign_key="Role(role_id)", on_delete="CASCADE")

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.user_id = kwargs.get('user_id')
        self.role_id = kwargs.get('role_id')
        self.foreign_keys = []

    def descriptor(cls):
        return "User_Role"

class Pet_Owner(Base):
    owner_id = Column(Integer, primary_key=True, foreign_key="Registered_User(user_id)", on_delete="CASCADE")

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.owner_id = kwargs.get('owner_id')
        self.foreign_keys = []

    def descriptor(cls):
        return "Pet_Owner"
    
class Species(Base):
    species_id = Column(Integer, primary_key=True, auto_increment=True)
    common_name = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.species_id = kwargs.get('species_id')
        self.common_name = kwargs.get('common_name')
        self.foreign_keys = []

    def descriptor(cls):
        return "Species"

class Breed(Base):
    breed_id = Column(Integer, primary_key=True, auto_increment=True)
    species_id = Column(Integer, foreign_key="Species(species_id)")
    breed_name = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.breed_id = kwargs.get('breed_id')
        self.species_id = kwargs.get('species_id')
        self.breed_name = kwargs.get('breed_name')
        self.foreign_keys = []

    def descriptor(cls):
        return "Breed"
    
class Pet(Base):
    pet_id = Column(Integer, primary_key=True, auto_increment=True)
    owner_id = Column(Integer, foreign_key="Pet_Owner(owner_id)", on_delete="CASCADE")
    breed_id = Column(Integer, foreign_key="Breed(breed_id)")
    name = Column(String)
    birth_date = Column(Date)
    gender = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.pet_id = kwargs.get('pet_id')
        self.owner_id = kwargs.get('owner_id')
        self.breed_id = kwargs.get('breed_id')
        self.name = kwargs.get('name')
        self.birth_date = kwargs.get('birth_date')
        self.gender = kwargs.get('gender')
        self.foreign_keys = []

    def descriptor(cls):
        return "Pet"
    
class Emergency_Contact(Base):
    contact_id = Column(Integer, primary_key=True, auto_increment=True)
    owner_id = Column(Integer, foreign_key="Pet_Owner(owner_id)", on_delete="CASCADE")
    contact_name = Column(String)
    phone_number = Column(String)
    relationship = Column(String)
    priority_level = Column(Integer)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.contact_id = kwargs.get('contact_id')
        self.owner_id = kwargs.get('owner_id')
        self.contact_name = kwargs.get('contact_name')
        self.phone_number = kwargs.get('phone_number')
        self.relationship = kwargs.get('relationship')
        self.priority_level = kwargs.get('priority_level')
        self.foreign_keys = []

    def descriptor(cls):
        return "Emergency_Contact"

class Appointment(Base):
    appointment_id = Column(Integer, primary_key=True, auto_increment=True)
    pet_id = Column(Integer, foreign_key="Pet(pet_id)", on_delete="CASCADE")
    appointment_type = Column(String)
    scheduled_date = Column(Date)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.appointment_id = kwargs.get("appointment_id")
        self.pet_id = kwargs.get("pet_id")
        self.appointment_type = kwargs.get('appointment_type')
        self.scheduled_date = kwargs.get('scheduled_date')
        self.foreign_keys = []

    def descriptor(cls):
        return "Appointment"

class Medical_Record(Base):
    record_id = Column(Integer, primary_key=True, auto_increment=True)
    pet_id = Column(Integer, foreign_key="Pet(pet_id)", on_delete="CASCADE")
    visit_date = Column(Date)
    visit_notes = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.record_id = kwargs.get('record_id')
        self.pet_id = kwargs.get('pet_id')
        self.visit_date = kwargs.get('visit_date')
        self.visit_notes = kwargs.get('visit_notes')
        self.foreign_keys = []

    def descriptor(cls):
        return "Medical_Record"
    
class Diagnosis(Base):
    diagnosis_id = Column(Integer, primary_key=True, auto_increment=True)
    record_id = Column(Integer, foreign_key="Medical_Record(record_id)", on_delete="CASCADE")
    diagnosis_name = Column(String)
    severity_level = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.diagnosis_id = kwargs.get('diagnosis_id')
        self.record_id = kwargs.get('record_id')
        self.diagnosis_name = kwargs.get('diagnosis_name')
        self.severity_level = kwargs.get('severity_level')
        self.foreign_keys = []

    def descriptor(cls):
        return "Diagnosis"

class Treatment_Protocol(Base):
    protocol_id = Column(Integer, primary_key=True, auto_increment=True)
    protocol_name = Column(String)
    success_rate = Column(Float)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.protocol_id = kwargs.get('protocol_id')
        self.protocol_name = kwargs.get('protocol_name')
        self.success_rate = kwargs.get('success_rate')
        self.foreign_keys = []

    def descriptor(cls):
        return "Treatment_Protocol"

class Treatment(Base):
    treatment_id = Column(Integer, primary_key=True, auto_increment=True)
    record_id = Column(Integer, foreign_key="Medical_Record(record_id)", on_delete="CASCADE")
    diagnosis_id = Column(Integer, foreign_key="Diagnosis(diagnosis_id)")
    protocol_id = Column(Integer, foreign_key="Treatment_Protocol(protocol_id)")
    treatment_name = Column(String)
    start_date = Column(Date)
    end_date = Column(Date)
    instructions = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.treatment_id = kwargs.get('treatment_id')
        self.record_id = kwargs.get('record_id')
        self.diagnosis_id = kwargs.get('diagnosis_id')
        self.protocol_id = kwargs.get('protocol_id')
        self.treatment_name = kwargs.get('treatment_name')
        self.start_date = kwargs.get('start_date')
        self.end_date = kwargs.get('end_date')
        self.instructions = kwargs.get('instructions')
        self.foreign_keys = []

    def descriptor(cls):
        return "Treatment"

class Treatment_Outcome(Base):
    outcome_id = Column(Integer, primary_key=True, auto_increment=True)
    treatment_id = Column(Integer, foreign_key="Treatment(treatment_id)", on_delete="CASCADE")
    outcome_date = Column(Date)
    outcome_status = Column(String)
    follow_up = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.outcome_id = kwargs.get('outcome_id')
        self.treatment_id = kwargs.get('treatment_id')
        self.outcome_date = kwargs.get('outcome_date')
        self.outcome_status = kwargs.get('outcome_date')
        self.follow_up = kwargs.get('follow_up')
        self.foreign_keys = []

    def descriptor(cls):
        return "Treatment_Outcome"

class Medication(Base):
    medication_id = Column(Integer, primary_key=True, auto_increment=True)
    generic_name = Column(String)
    brand_name = Column(String)
    information = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.medication_id = kwargs.get('medication_id')
        self.generic_name = kwargs.get('generic_name')
        self.brand_name = kwargs.get('brand_name')
        self.information = kwargs.get('information')
        self.foreign_keys = []
    
    def descriptor(cls):
        return "Medication"

class Side_Effect(Base):
    side_effect_id = Column(Integer, primary_key=True, auto_increment=True)
    side_effect_name = Column(String)
    severity = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.side_effect_id = kwargs.get('side_effect_id')
        self.side_effect_name = kwargs.get('side_effect_name')
        self.severity = kwargs.get('severity')
        self.foreign_keys = []

    def descriptor(cls):
        return "Side_Effect"

class Medication_Side_Effect(Base):
    medication_id = Column(Integer, primary_key=True, foreign_key="Medication(medication_id)", on_delete="CASCADE")
    side_effect_id = Column(Integer, primary_key=True, foreign_key="Side_Effect(side_effect_id)", on_delete="CASCADE")

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.medication_id = kwargs.get('medication_id')
        self.side_effect_id = kwargs.get('side_effect_id')
        self.foreign_keys = []

    def descriptor(cls):
        return "Medication_Side_Effect"

class Billing_Record(Base):
    billing_id = Column(Integer, primary_key=True, auto_increment=True)
    treatment_id = Column(Integer, foreign_key="Treatment(treatment_id)", on_delete="CASCADE")
    total_amount = Column(Float)
    payment_status = Column(String, default="pending")
    billing_date = Column(Date)
    due_date = Column(Date)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.billing_id = kwargs.get('billing_id')
        self.treatment_id = kwargs.get('treatment_id')
        self.total_amount = kwargs.get('total_amount')
        self.payment_status = kwargs.get('payment_status')
        self.billing_date = kwargs.get('billing_date')
        self.due_date = kwargs.get('due_date')
        self.foreign_keys = []

    def descriptor(cls):
        return "Billing_Record"

class Veterinary_Practice(Base):
    practice_id = Column(Integer, primary_key=True, auto_increment=True)
    practice_name = Column(String)
    practice_type = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.practice_id = kwargs.get('practice_id')
        self.practice_name = kwargs.get('practice_name')
        self.practice_type = kwargs.get('practice_type')
        self.foreign_keys = []

    def descriptor(cls):
        return "Veterinary_Practice"

class Geographic_Health_Patterns(Base):
    pattern_id = Column(Integer, primary_key=True, auto_increment=True)
    region_name = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.pattern_id = kwargs.get('pattern_id')
        self.region_name = kwargs.get('region_name')
        self.foreign_keys = []

    def descriptor(cls):
        return "Geographic_Health_Patterns"

class Outbreak_Trend(Base):
    trend_id = Column(Integer, primary_key=True, auto_increment=True)
    pattern_id = Column(Integer, foreign_key="Geographic_Health_Patterns(pattern_id)", on_delete="CASCADE")
    observation_date = Column(Date)
    case_count = Column(Integer)
    disease_type = Column(String)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.trend_id = kwargs.get('trend_id')
        self.pattern_id = kwargs.get('pattern_id')
        self.observation_date = kwargs.get('observation_date')
        self.case_count = kwargs.get('case_count')
        self.disease_type = kwargs.get('disease_type')
        self.foreign_keys = []

    def descriptor(cls):
        return "Outbreak_Trend"

# class Company(Base):
#     """Company model represents a company entity in the system."""

#     # Define columns using the Column class and the appropriate types from datatypes.py
#     id = Column(Integer, primary_key=True)
#     title = Column(String(), nullable=False)
#     num_employees = Column(Integer, default=0)
#     field = Column(String(), nullable=False)
#     is_active = Column(Boolean, default=True)


#     def __init__(self, **kwargs):
#         # Initialize attributes using kwargs, inherited from Base class
#         super().__init__(**kwargs)
#         self.title = kwargs.get('title')
#         self.num_employees = kwargs.get('num_employees', 0)
#         self.field = kwargs.get('field')
#         self.is_active = kwargs.get('is_active', True)
#         self.foreign_keys = []

#     # Custom method to deactivate the user
#     def deactivate(self):
#         """Deactivate the user (set is_active to False)."""
#         self.is_active = False
#         self.save()  # Save the updated instance back to the database

#     # Create the table User if it doesn't exist in the schema.
#     def create(self):
#         self.create_table()

#     # Add custom foreign keys:
#     # Optimization tip #1: would be nice to implement this in the base model. That way, we don't need to make redundant code for every model
#     # Optimization tip #2: make your models support also composite keys (e.g., PK/FK).
#     def foreign_key(self, key, on_delete, on_update):
#         self.foreign_keys.append(Column(Integer, foreign_key=key, on_delete=on_delete, on_update=on_update))

#     @classmethod
#     def descriptor(cls):
#         return cls.__name__.lower()

# class User(Base):
#     """User model represents a user entity in the system."""

#     # Define columns using the Column class and the appropriate types from datatypes.py
#     id = Column(Integer, primary_key=True)
#     name = Column(String(), nullable=False)
#     email = Column(String(), nullable=True)
#     age = Column(Integer)
#     is_active = Column(Boolean, default=True)


#     def __init__(self, **kwargs):
#         # Initialize attributes using kwargs, inherited from Base class
#         super().__init__(**kwargs)
#         self.name = kwargs.get('name')
#         self.email = kwargs.get('email')
#         self.age = kwargs.get('age')
#         self.is_active = kwargs.get('is_active', True)
#         self.foreign_keys = []

#     # Add custom foreign keys:
#     # Optimization tip #1: would be nice to implement this in the base model. That way, we don't need to make redundant code for every model
#     # Optimization tip #2: make your models support also composite keys (e.g., PK/FK).
#     def foreign_key(self, key, on_delete, on_update):
#         self.foreign_keys.append(Column(Integer, foreign_key=key, on_delete=on_delete, on_update=on_update))

#     # Custom method to check if the user is an adult
#     def is_adult(self):
#         """Check if the user is an adult."""
#         return self.age >= 18

#     # Custom method to deactivate the user
#     def deactivate(self):
#         """Deactivate the user (set is_active to False)."""
#         self.is_active = False
#         self.save()  # Save the updated instance back to the database

#     @classmethod
#     def descriptor(cls):
#         return cls.__name__.lower()
