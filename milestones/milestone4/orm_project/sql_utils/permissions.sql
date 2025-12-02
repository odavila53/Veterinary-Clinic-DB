DROP USER IF EXISTS 'ormtester'@'localhost';

CREATE USER 'ormtester'@'localhost' IDENTIFIED WITH caching_sha2_password BY 'mypassword';

GRANT SELECT, INSERT, UPDATE, CREATE ON veterinary_clinic.Appointment TO 'ormtester'@'localhost';
GRANT SELECT, INSERT, UPDATE, CREATE ON veterinary_clinic.Diagnosis TO 'ormtester'@'localhost';