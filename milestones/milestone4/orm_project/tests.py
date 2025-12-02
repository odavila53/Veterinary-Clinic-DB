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

from milestones.milestone4.orm_project.models.models import *

"""
Example usage with sample models.
You should **delete** this sample code and write your own tests using the models you create.
Make sure to test all major models and relationships defined in your project’s database schema.
"""

# Create a new company with title AI Labs
ai_labs = Company()
ai_labs.title = "AI Labs"
ai_labs.num_employees = 3
ai_labs.field = "Engineering"
ai_labs.save()

# Create a new user
john = User(name="John Doe", email="john@example.com", age=30)

# Update user fields
john.email = "johndoe@example.com"
john.age = 32
john.save()

# Query all users in the database
# Equivalent to: SELECT * FROM User;
users = User.get_all()
for user in users:
    print(user.name, user.email)

# Retrieve a user by ID
# Equivalent to: SELECT * FROM User WHERE User.id = 1;
user = User.get(id=1)
print(f"User active status: {user.is_active}")

# Assign this user to the company
# Equivalent to: ALTER TABLE User ADD COLUMN company_id INT FOREIGN KEY REFERENCES User(id) ON DELETE CASCADE ON UPDATE CASCADE;
john.foreign_key(key=ai_labs.id, on_delete='CASCADE', on_update='CASCADE')

# Delete a user by ID
# Equivalent to: DELETE FROM USER WHERE User.id = 2;
User.delete(id=2)

# Join: Get all employees working for AI Labs company
# This is similar to: SELECT * FROM User JOIN Company ON Company.id = User.company_id WHERE Company.title = "AI Labs";
# Note that it would also be a good approach to create an employee model to handle specific employee logic
employees = ai_labs.join(User.descriptor())
for employee in employees:
    print(f"{employee.john.name} works for {employee.ai_labs.title}")

# Deactivate the company (without deleting it)
# This prevents it from being used by new records until reactivated
# Equivalent to: UPDATE Company SET is_active = FALSE WHERE Company.id = [the id of ai_labs entity (dynamically assigned by the ORM)];
ai_labs.deactivate()

"""
Now remove the example code above and begin testing your own models below.
Make sure your tests reflect the structure of your actual database schema.
"""
