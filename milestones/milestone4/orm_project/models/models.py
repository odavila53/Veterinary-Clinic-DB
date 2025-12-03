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
from milestones.milestone4.orm_project.orm.datatypes import Integer, String, Boolean
from milestones.milestone4.orm_project.orm.base import Base

class User(Base):
    #  Base table for all users in the system
    pass

class User_Phone(Base):
    # Stores multiple phone numbers for users (composite PK)
    pass

class Address(Base):
    pass

class Registered_User(Base):
    pass

class Veterinarian(Base):
    # Specific roles for Vets
    pass

class Account(Base):
    pass

class Role(Base):
    pass

class Permission(Base):
    pass

class Role_Permission(Base):
    pass

class User_Role(Base):
    pass

class Pet_Owner(Base):
    pass

class Species(Base):
    pass

class Breed(Base):
    pass

class Pet(Base):
    pass

class Emergency_Contact(Base):
    pass

class Appointment(Base):
    pass

class Medical_Record(Base):
    pass

class Diagnosis(Base):
    pass

class Treatment_Protocol(Base):
    pass

class Treatment(Base):
    pass

class Treatment_Outcome(Base):
    pass

class Medication(Base):
    pass

class Side_Effect(Base):
    pass

class Medication_Side_Effect(Base):
    pass

class Billing_Record(Base):
    pass

class Veterinary_Practice(Base):
    pass

class Geographic_Health_Patterns(Base):
    pass

class Outbreak_Trend(Base):
    pass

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






