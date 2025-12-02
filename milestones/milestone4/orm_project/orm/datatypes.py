# datatypes.py
#
# This file defines the data types used in the ORM framework. Each class represents
# a specific column type that can be used in the database schema. These types
# are then used by the ORM's base class to define columns in database tables.
#
# The `Column` class in the ORM will reference these data types to configure the
# column's behavior, such as validating values, determining the SQL representation,
# and enforcing constraints.
#
# For example,
#   - The `Integer` class represents an INTEGER column type in SQL.
#   - The `String` class represents a TEXT column type with an optional length constraint.
#   - The `Boolean` class represents a BOOLEAN column type.
#
# Students should implement the missing methods for each type (e.g., `get_sql`, `validate`)
# to ensure proper integration with the ORM and the generation of valid SQL queries.
#
# Example usage in the ORM base class:
#
#   class User:
#       id = Column(Integer, primary_key=True)   # An INTEGER primary key column
#       name = Column(String(255), nullable=False)  # A TEXT column with a length of 255, not nullable
#       is_active = Column(Boolean, default=True)  # A BOOLEAN column with a default value of True
#       created_at = Column(Date)  # A DATE column
#
#   This would represent a "User" table with columns: "id", "name", "is_active", and "created_at".
#   The ORM will use the data types (Integer, String, Boolean, Date) to validate values and generate
#   SQL queries when interacting with the database.

class Integer:
    def __init__(self, type="INTEGER", length=None):
        # self.type is the user's input
        self.type = type
        self.length = length

    # TODO: Implement a method to validate if the integer type is within valid ranges (e.g., for different database systems)
    def validate(self):
        valid_int_types = {"INTEGER", "SMALLINT", "TINYINT", "MEDIUMINT", "BIGINT", "INT"}
        # Using upper() since datatypes in SQL are uppercase
        if self.type.upper() not in valid_int_types:
            raise ValueError(f"Invalid integer type '{self.type}'. Must be one of {valid_int_types}")

    # TODO: Implement a method to get the SQL representation of the integer type (e.g., "INTEGER", "TINYINT", ...)
    def to_sql(self):
        self.validate()
        if self.length is None:
            pass
        elif self.length < 1:
            raise ValueError(f"Invalid integer length '{self.length}'. Must have at least length of 1.")

class String:
    def __init__(self, type='TEXT', length=None):
        self.type = type
        self.length = length

    # TODO: Implement a method to validate if the length is a positive integer and within valid database constraints
    def validate_length(self):
        # valid_string_types = {"CHAR", "VARCHAR", "BINARY", "TINYTEXT", "MEDIUMTEXT", "TEXT", "LONGTEXT"}
        # isinstance(): Returns true if specified object is of the specified type
        if self.length is not None:
            is_valid = isinstance(self.length, int) and self.length >= 1
            if not is_valid:
                raise ValueError(f"Invalid length {self.length}")
    # TODO: Implement a method to get the SQL representation of the string type, including length if provided (e.g., "TEXT(255), VARCHAR(255), CHAR(2) ...")
    def to_sql(self):
        self.validate_length()
        # if self.length:
        #     return f"{self.type.upper()}({self.length})"
        # return self.type.upper()
        return f"{self.type.upper()}({self.length})" if self.length else self.type.upper()

class Float:
    def __init__(self, type='FLOAT'):
        self.type = type

    # TODO: Implement a method to validate if the float type fits the allowed precision for the database (e.g., not exceeding maximum limits)
    def validate(self):
        # Same logic as Integer class
        valid_float_types = {"FLOAT", "DOUBLE", "DECIMAL", "NUMERIC", "REAL"}

        if self.type.upper() not in valid_float_types:
            raise ValueError(f"Invalid float type '{self.type}'. Must be one of {valid_float_types}")

    # TODO: Implement a method to get the SQL representation of the float type (e.g., "REAL")
    def to_sql(self):
        self.validate()
        return self.type.upper()

class Boolean:
    def __init__(self):
        self.type = "BOOLEAN"

    # TODO: Implement a method to validate if the boolean type is correctly represented (should only allow True, False, or NULL)
    def validate(self):
        # BOOLEAN is the only datatype when declared
        if self.type.upper() != "BOOLEAN":
            raise ValueError("Boolean type must be 'BOOLEAN'")

    # TODO: Implement a method to get the SQL representation of the boolean type (e.g., "BOOLEAN")
    def to_sql(self):
        self.validate()
        return "BOOLEAN"

class Date:
    def __init__(self, type='DATE'):
        self.type = type

    # TODO: Implement a method to validate if the date type is correctly formatted (e.g., for DATE: "YYYY-MM-DD")
    def validate(self):
        # Note: types such as CURDATE, NOW(), etc is the content. This file only handles defining the type
        # How to check for "YYYY-MM-DD" format?
        valid_date_types = {"DATE", "DATETIME", "TIMESTAMP", "YEAR", "TIME"}
        if self.type.upper() not in valid_date_types:
            raise ValueError(f"Invalid date type '{self.type}'. Must be one of {valid_date_types}")

    # TODO: Implement a method to get the SQL representation of the date type (e.g., "DATE", "TIMESTAMP", "DATETIME"...)
    def to_sql(self):
        self.validate()
        return self.type.upper()

class Blob:
    def __init__(self):
        self.type = "BLOB"

    # TODO: Implement a method to validate if the BLOB type is appropriately used for binary data storage
    def validate(self):
        # valid_blob_types = {"BLOB", "TINYBLOB", "MEDIUMBLOB", "LONGBLOB"}
        if self.type.upper() != "BLOB":
            raise ValueError(f"Blob type must be 'BLOB'")

    # TODO: Implement a method to get the SQL representation of the BLOB type (e.g., "BLOB")
    def to_sql(self):
        self.validate()
        return "BLOB"