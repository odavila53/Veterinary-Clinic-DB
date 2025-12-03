# columns.py
#
# This file defines the `Column` class used in the ORM framework. Each instance of
# the `Column` class represents a single column in a database table. The `Column` class
# allows us to define the column's data type, constraints (e.g., primary key, nullable, etc.),
# and foreign key relationships.
#
# The `Column` class is used by the ORM framework to map the attributes of Python classes
# (like `User`, `Post`, etc.) to actual database tables. The ORM will automatically generate
# the necessary SQL queries based on these column definitions.
#
# The `Column` class handles attributes such as:
#   - `column_type`: The type of the column (e.g., INTEGER, TEXT).
#   - `primary_key`: Whether the column is part of the primary key.
#   - `nullable`: Whether the column can be null.
#   - `unique`: Whether the column values must be unique.
#   - `foreign_key`: The foreign key constraint that relates to another table.
#
# Students need to implement the following methods to complete the functionality of this class:
#   - `get_sql()`: Generates the SQL representation of the column.
#   - `validate_type()`: Validates that the column's type is supported.
#   - `is_primary_key()`: Checks if the column is part of the primary key.
#   - `to_dict()`: Returns the column's configuration as a dictionary.
#   - `get_constraints()`: Generates a string of the column's constraints (e.g., "NOT NULL").
#   - `is_foreign_key()`: Checks if the column is a foreign key.
#
# Example usage in the ORM base class:
#
#   class User:
#       id = Column(Integer, primary_key=True)  # Primary key column of type Integer
#       name = Column(String(255), nullable=False)  # String column, not nullable
#       email = Column(String(100), unique=True)  # String column, with a unique constraint
#       created_at = Column(Date)  # Date column
#       profile_id = Column(Integer, foreign_key='Profile(id)')  # Foreign key referencing 'Profile' table
#
#   The ORM will use these `Column` instances to define the table schema and generate the
#   corresponding SQL for table creation, validation, and foreign key enforcement.


class Column:
    def __init__(self, column_type, primary_key=False, nullable=True, unique=False, foreign_key=None, default=True, on_delete=None, on_update=None, auto_increment=False):
        self.type = column_type
        self.primary_key = primary_key
        self.nullable = nullable
        self.unique = unique
        self.foreign_key = foreign_key
        self.on_update = on_update
        self.on_delete = on_delete
        self.default = default
        self.auto_increment = auto_increment

    # TODO: Implement a method to return the SQL representation of the column (e.g., "VARCHAR(255) NOT NULL")
    def to_sql(self):
        # The column definition consists of the TYPE + CONSTRAINTS (e.g. VARCHAR(255) NOT NULL)
        # If the user passed the class 'Integer', then turn it into Integer()
        if isinstance(self.type, type):
            instance_type = self.type()
        else:
            instance_type = self.type

        # Get the SQL for the type (e.g. VARCHAR(255))
        sql_type = instance_type.to_sql()
        # Get the constraints
        constraints = self.get_constraints()

        if constraints:
            return f"{sql_type} {constraints}"
        
        return sql_type

    # TODO: Implement a method to validate if the column's type is valid (e.g., check against allowed types like INT, VARCHAR, etc.)
    def validate_type(self):
        # Access it to see if it even exists
        try:
            self.type.validate()
            return True
        except ValueError:
            return False

    # TODO: Implement a method to check if the column is part of a primary key.
    def is_primary_key(self):
        return self.primary_key

    # TODO: Implement a method to return a dictionary representation of the column (e.g., {"type": "VARCHAR", "nullable": True, ...})
    def to_dict(self):
        return {
            "type": self.type.to_sql(),
            # Boolean flags
            "primary_key": self.primary_key,
            "nullable": self.nullable,
            "unique": self.unique,
            # Might not have any values
            "foreign_key": self.foreign_key,
            "on_delete": self.on_delete,
            "on_update": self.on_update,
            "default": self.default,
        }

    # TODO: Implement a method to generate the column's constraints as a string (e.g., "NOT NULL", "UNIQUE", "REFERENCES TableName(column_name)")
    def get_constraints(self):
        """ SQL constraints for columns are usually in this order:
                1. Primary Key, Autoincrement
                2. Not null/unique
                3. Default values
                4. References/foreign key
        """
        constraints = []
        if self.primary_key:
            constraints.append("PRIMARY KEY")
        if self.auto_increment:
            constraints.append("AUTOINCREMENT")
        if not self.nullable:
            constraints.append("NOT NULL")
        if self.unique:
            constraints.append("UNIQUE")
        if self.default is not None and self.default is not True:
            # Handle the different types of defaults
            if isinstance(self.default, str):
                constraints.append(f"DEFAULT '{self.default}'")
            else:
                constraints.append(f"DEFAULT {self.default}")
        if self.foreign_key:
            constraints.append(f"REFERENCES {self.foreign_key}")
            if self.on_delete:
                constraints.append(f"ON DELETE {self.on_delete}")
            if self.on_update:
                constraints.append(f"ON UPDATE {self.on_update}")
        
        return " ".join(constraints)

    # TODO: Implement a method to check if the column has a foreign key constraint.
    def is_foreign_key(self):
        # Foreign keys attribute will have a value thats not NULL
        if self.foreign_key is None:
            return True
        else:
            return False
