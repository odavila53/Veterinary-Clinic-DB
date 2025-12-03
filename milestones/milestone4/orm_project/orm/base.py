# base.py
#
# This file defines the `Base` class, which serves as the foundation for all ORM models.
# The `Base` class provides essential methods for interacting with the database, such as:
#   - `save()`: Insert or update the current model instance in the database.
#   - `_insert()`: Insert the current instance into the database (private method).
#   - `_update()`: Update the current instance in the database (private method).
#   - `get()`: Retrieve a record by its ID.
#   - `delete()`: Delete a record by its ID.
#   - `all()`: Retrieve all records of the model from the database.
#   - `query()`: Query records based on filter conditions.
#   - `create_schema()`: Generate the schema (sql code) for the model in the database.
#   - `create()`: Uses the generated schema from the previous function to create a table in the database based on the model's schema.
#   - `join()`: Join multiple models together for data retrieval.
#   - `where()`: Add WHERE conditions to queries.
#   - `having()`: Add HAVING conditions to queries.
#   - `group_by()`: Add GROUP BY clauses to queries.
#
# Connection management is critical. Every method interacting with the database must:
#   - Open a new connection and cursor at the start of the operation.
#   - Close the cursor and connection after the operation is complete,
#     whether the operation is successful or not, to avoid memory leaks.
#   - Transactions must be committed on success, and rolled back on failure.
#
# Students should implement proper connection management in each method, including:
#   - Using `try`, `except`, and `finally` to ensure the connection and cursor are always closed.
#   - Handling potential exceptions during database operations and performing rollbacks if needed.
#
# The `Base` class is meant to be subclassed, and any model that extends `Base` will automatically
# inherit the methods for database interaction.


# from milestones.milestone4.orm_project.orm.dbconnectors import MySQL
# from milestones.milestone4.orm_project.orm.columns import Column
from orm.dbconnectors import MySQL
from orm.columns import Column

class Base:
    def __init__(self, **kwargs):
        """Initialize model instance with attributes."""
        self._db = MySQL() # instance of MySQL connector
        for key, value in kwargs.items():
            setattr(self, key, value)

    def save(self):
        """Insert or update the record in the database.

        TODO:
            - If the model instance has an `id`, call `_update()` to update the existing record.
            - Otherwise, call `_insert()` to insert the new record.
            - Ensure connection and cursor management is handled properly (open and close as needed).
        """

        # Users don't need to know if they are inserting or updating. They would just call save()
        # Check if the instance has an 'id' attribute with a value
            # hasattr(): Check if the attribute exists
            # getatrr(): Gets the value (None if not set)
        if hasattr(self, 'id') and getattr(self, 'id') is not None:
            self._update()
        else:
            self._insert()

    def _insert(self):
        """Insert the current instance into the database.

        TODO:
            - Open a new connection and cursor.
            - Construct the `INSERT` SQL query to add the model instance.
            - Ensure the connection and cursor are properly closed after the operation, even if an error occurs.
            - Commit the transaction if successful; rollback if there's an error.
        """
        conn, cursor = MySQL.get_instance()

        # Get the table name from class name (User -> 'users)
        table_name = self.__class__.__name__.lower()

        # Get all the column definitions from the class
        columns = self.__class__.columns()
        column_names = []
        values = []

        # Iterate through the list of column names and their values
        for col_name, col_def in columns.items():
            # Skip auto increment columns
            if col_def.auto_increment:
                continue
            # Get the value from the instance if it exists
            if hasattr(self, col_name):
                column_names.append(col_name)
                values.append(getattr(self, col_name))

        # Constructing SQL query
        placeholders = ', '.join(['%s'] * len(values))
        columns_str = ', '.join(column_names)
        sql = f"INSERT INTO {table_name} ({columns_str}) VALUES ({placeholders})"

        # Execute with proper error handling
        try:
            # Execute query
            cursor.execute(sql, values)
            # Commit transaction if successful
            conn.commit()
            # Store the auto generated ID in this instance
            self.id = cursor.lastrowid
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            # Make sure the connection and cursor are closed
            cursor.close()
            conn.close()
    
    def _update(self):
        """Update the current instance in the database.

        TODO:
            - Open a new connection and cursor.
            - Construct the `UPDATE` SQL query to modify the existing record.
            - Ensure the connection and cursor are properly closed after the operation, even if an error occurs.
            - Commit the transaction if successful; rollback if there's an error.
        """
        # Ex: UPDATE users SET name = %s, email = %s WHERE id = %s
        conn, cursor = MySQL.get_instance()

        # Get the table name from class name
        table_name = self.__class__.__name__.lower()
        # Get all column definitions from class
        columns = self.__class__.columns()
        # SET clause: name = %s, email = %s
        set_parts = []
        values = []

        for col_name, col_def in columns.items():
            # Get the value from this instance if it exists
            if hasattr(self, col_name):
                set_parts.append(f"{col_name} = %s")
                values.append(getattr(self, col_name))

        # Add it to the values list for the WHERE clause
        values.append(self.id)

        # Build SQL query
        set_clause = '. '.join(set_parts)
        sql = f"UPDATE {table_name} SET {set_clause} WHERE id = %s"

        try:
            cursor.execute(sql, values)
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    @classmethod
    def get(cls, table, id):
        """Retrieve a record from the database by its ID.

        TODO:
            - Open a connection and cursor.
            - Construct the `SELECT` SQL query to fetch the record by its primary key (`id`).
            - Ensure the connection and cursor are properly closed after the operation.
            - Handle potential exceptions using `try`, `except`, and `finally` blocks.
        """
        conn, cursor = MySQL.get_instance()

        # Build SELECT query. %s is a placeholder
        sql = f"SELECT * FROM {table} WHERE id = %s"

        try:
            # Execute query with id as a parameter
            cursor.execute(sql, (id,))
            # Get one row (id should be unique since its a PK). row holds the data
            row = cursor.fetchone()

            # If nothing if found, return None
            if row is None:
                return None
            
            # Create a new instance of this class
            instance = cls()

            for key, value in row.items():
                # Set the attributes for the instance
                # setattr(): (obj, name, value). Allows the user to map the model without knowing the column names in advance?
                setattr(instance, key, value)

            return instance
        except Exception as e:
            print(f"Error fetching record: {e}")
            raise e
        finally:
            cursor.close()
            conn.close()


    @classmethod
    def delete(cls, id):
        """Delete a record from the database by its ID.

        TODO:
            - Open a connection and cursor.
            - Construct the `DELETE` SQL query to remove the record by its primary key (`id`).
            - Ensure the connection and cursor are properly closed after the operation.
            - Commit the transaction if successful; rollback if there's an error.
        """
        # DELETE FROM table_name WHERE id = %s
        conn, cursor = MySQL.get_instance()

        # Get table name from class name
        table_name = cls.__name__.lower()

        # Build DELETE query
        sql = f"DELETE FROM {table_name} WHERE id = %s"

        try:
            # Execute query with id
            cursor.execute(sql, (id,))
            # Commit. Should make the deletion permanent
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    @classmethod
    def all(cls):
        """Retrieve all records of this model from the database.

        TODO:
            - Open a connection and cursor.
            - Construct the `SELECT` SQL query to fetch all records.
            - Ensure the connection and cursor are properly closed after the operation.
            - Return the results as instances of the model.
        """
        pass
        conn, cursor = MySQL.get_instance()
        table_name = cls.__name__.lower()

        sql = f"SELECT * FROM {table_name}"

        try:
            cursor.execute(sql)
            
            # Get all rows. fetchall() returns a list of dictionaries
            # Ex: [{'id': 1, 'name': 'Alice'}, ...]
            rows = cursor.fetchall()

            # Convert the list of dictionaries into objects
            results = []
            for row in rows:
                # Create new instance for specific row
                instance = cls()
                # Fill the instance with the data
                for key, value in row.items():
                    setattr(instance, key, value)
                
                # Add the finished object to the list
                results.append(instance)
            return results
        except Exception as e:
            print(f"Error fetching all records: {e}")
            raise e
        finally:
            cursor.close()
            conn.close()

    @classmethod
    def query(cls, **filters):
        """Query records based on filters.
        **filters: Captures keyword arguments as a dictionary
            Ex: query(name="Alice", age=25) -> filters = {'name': 'Alice', 'age': 25}
                SELECT * FROM users WHERE name = %s AND status = %s

        TODO:
            - Open a connection and cursor.
            - Construct the `SELECT` SQL query using the provided filters as conditions.
            - Ensure the connection and cursor are properly closed after the operation.
            - Return the results as instances of the model.
        """
        conn, cursor = MySQL.get_instance()
        table_name = cls.__name__.lower()

        # If there are no filters
        if not filters:
            sql = f"SELECT * FROM {table_name}"
            values = []
        else:
            # Separate column names from the values
            where_parts = []
            values = []
            for column, value in filters.items():
                where_parts.append(f"{column} = %s")
                values.append(value)
            # join both parts with AND
            where_and_join = ' AND '.join(where_parts)
            sql = f"SELECT * FROM {table_name} WHERE {where_and_join}"

        try:
            # Pass values as the second argument
            cursor.execute(sql, values)
            rows = cursor.fetchall()

            results = []
            for row in rows:
                instance = cls()
                for key, val in row.items():
                    # setattr allows us to load the data
                    setattr(instance, key, val)
                results.append(instance)
            return results
        except Exception as e:
            # If a read fails
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    @classmethod
    def create(cls):
        """Create a table for an existing schema.

        For every column, we should get its SQL def, then combine it into a CREATE TABLE

        TODO:
            - Open a connection and cursor.
            - Construct the `CREATE TABLE` SQL query using the provided schema.
            - Ensure the connection and cursor are properly closed after the operation.
            - Commit the transaction if successful; rollback if there's an error.
        """
        conn, cursor = MySQL.get_instance()

        try:
            # Get the SQL string and run it
            sql = cls.create_schema()
            cursor.execute(sql)
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    @classmethod
    def create_schema(cls):
        """Generate the schema for the model in the database.

        TODO:
            - Open a connection and cursor.
            - Construct the `CREATE SCHEMA` SQL query using the provided descriptor.
            - Ensure the connection and cursor are properly closed after the operation.
            - Commit the transaction if successful; rollback if there's an error.
        """
        table_name = cls.__name__.lower()
        columns = cls.columns()
        column_defs = []

        # Loop through columns to build: id -> id INTEGER PRIMARY KEY AUTO_INCREMENT
        for col_name, col_obj in columns.items():
            col_sql = col_obj.to_sql()
            column_defs.append(f"{col_name} {col_sql}")

        columns_sql = ', '.join(column_defs)
        # IF NOT EXISTS
        sql = f"CREATE TABLE {table_name} ({columns_sql})"

        return sql

    @classmethod
    def join(cls, models):
        """Join multiple models to organize your data.

        TODO:
            - Open a connection and cursor.
            - Construct the appropriate `JOIN` SQL query to combine data from multiple models.
            - Ensure the connection and cursor are properly closed after the operation.
            - Return the joined results.
        """
        conn, cursor = MySQL.get_instance()

        # Join two models together
        table1 = cls.__name__.lower()
        sql = f"SELECT * FROM {table1}"

        # Add each JOIN. Loops through the list of models to join
        for model, on_clause in models:
            table2 = model.__name__.lower()
            sql += f" JOIN {table2} ON {on_clause}"

        try:
            # Execute query. Return a list of dic containing columns from all joins
            cursor.execute(sql)
            rows = cursor.fetchall()
            return rows
        except Exception as e:
            raise e
        finally:
            cursor.close()
            conn.close()
    
    @classmethod
    def where(cls, **conditions):
        """Add WHERE conditions to a query.

        TODO:
            - This method should help in adding WHERE conditions to any SELECT query.
            - Build the WHERE clause dynamically based on the given conditions (e.g., `WHERE column = value`).
            - Return the generated WHERE condition string.
        """
        pass

    @classmethod
    def having(cls, **conditions):
        """Add HAVING conditions to a query.

        TODO:
            - This method should help in adding HAVING conditions to a query.
            - Construct the HAVING clause dynamically (useful when performing aggregate functions).
            - Return the generated HAVING condition string.
        """
        pass

    @classmethod
    def group_by(cls, *columns):
        """Add GROUP BY clauses to a query.

        TODO:
            - This method should help in adding GROUP BY clauses to any SELECT query.
            - Construct the GROUP BY clause dynamically based on the provided columns (e.g., `GROUP BY column1, column2`).
            - Return the generated GROUP BY condition string.
        """
        

    # Got error?
    @classmethod
    def columns(cls):
        # creates columns in this form
        # {album_id: Column(primary_key, auto_increment, integer)
        return {field: column for field, column in cls.__dict__.items() if isinstance(column, Column)}