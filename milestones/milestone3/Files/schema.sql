DROP DATABASE IF EXISTS veterinary_clinic;
CREATE DATABASE veterinary_clinic;
USE veterinary_clinic;

CREATE TABLE User (
                      user_id INT AUTO_INCREMENT PRIMARY KEY,
                      tracking_id INT
);

-- Using ON DELETE CASCADE so I don't have to manually handle deletions
CREATE TABLE User_Phone (
                            user_id INT,
                            phone_number VARCHAR(20),
                            phone_type VARCHAR(20) DEFAULT 'mobile',
                            PRIMARY KEY (user_id, phone_number),
                            FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

CREATE TABLE Address (
                         address_id INT AUTO_INCREMENT PRIMARY KEY,
                         street VARCHAR(100),
                         city VARCHAR(50),
                         state VARCHAR(2)
);

CREATE TABLE Registered_User (
                                 user_id INT PRIMARY KEY,
                                 address_id INT,
                                 first_name VARCHAR(50),
                                 last_name VARCHAR(50),
                                 email VARCHAR(100) UNIQUE,
                                 registration_date DATE,
                                 FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
                                 FOREIGN KEY (address_id) REFERENCES Address(address_id)
);

CREATE TABLE Veterinarian (
                              user_id INT PRIMARY KEY,
                              license_number VARCHAR(50),
                              license_expire DATE,
                              years_exp INT,
                              FOREIGN KEY (user_id) REFERENCES Registered_User(user_id) ON DELETE CASCADE
);

CREATE TABLE Account (
                         account_id INT AUTO_INCREMENT PRIMARY KEY,
                         user_id INT,
                         last_login DATETIME,
                         activation_status VARCHAR(20) DEFAULT 'inactive',
                         FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

CREATE TABLE Role (
                      role_id INT AUTO_INCREMENT PRIMARY KEY,
                      role_type VARCHAR(50),
                      tracking_id INT
);

CREATE TABLE Permission (
                            permission_id INT AUTO_INCREMENT PRIMARY KEY,
                            permission_name VARCHAR(50) UNIQUE
);

CREATE TABLE Role_Permission (
                                 role_id INT,
                                 permission_id INT,
                                 PRIMARY KEY (role_id, permission_id),
                                 FOREIGN KEY (role_id) REFERENCES Role(role_id) ON DELETE CASCADE,
                                 FOREIGN KEY (permission_id) REFERENCES Permission(permission_id) ON DELETE CASCADE
);

CREATE TABLE User_Role (
                           user_id INT,
                           role_id INT,
                           PRIMARY KEY (user_id, role_id),
                           FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
                           FOREIGN KEY (role_id) REFERENCES Role(role_id) ON DELETE CASCADE
);

CREATE TABLE Pet_Owner (
                           owner_id INT PRIMARY KEY,
                           FOREIGN KEY (owner_id) REFERENCES Registered_User(user_id) ON DELETE CASCADE
);

CREATE TABLE Species (
                         species_id INT AUTO_INCREMENT PRIMARY KEY,
                         common_name VARCHAR(50)
);

CREATE TABLE Breed (
                       breed_id INT AUTO_INCREMENT PRIMARY KEY,
                       species_id INT,
                       breed_name VARCHAR(50),
                       FOREIGN KEY (species_id) REFERENCES Species(species_id)
);

CREATE TABLE Pet (
                     pet_id INT AUTO_INCREMENT PRIMARY KEY,
                     owner_id INT,
                     breed_id INT,
                     name VARCHAR(50),
                     birth_date DATE,
                     gender CHAR(1),
                     FOREIGN KEY (owner_id) REFERENCES Pet_Owner(owner_id) ON DELETE CASCADE,
                     FOREIGN KEY (breed_id) REFERENCES Breed(breed_id)
);

CREATE TABLE Emergency_Contact (
                                   contact_id INT AUTO_INCREMENT PRIMARY KEY,
                                   owner_id INT,
                                   contact_name VARCHAR(100),
                                   phone_number VARCHAR(20),
                                   relationship VARCHAR(50),
                                   priority_level INT,
                                   FOREIGN KEY (owner_id) REFERENCES Pet_Owner(owner_id) ON DELETE CASCADE
);

CREATE TABLE Appointment (
                             appointment_id INT AUTO_INCREMENT PRIMARY KEY,
                             pet_id INT,
                             appointment_type VARCHAR(50),
                             scheduled_date DATETIME,
                             FOREIGN KEY (pet_id) REFERENCES Pet(pet_id) ON DELETE CASCADE
);

CREATE TABLE Medical_Record (
                                record_id INT AUTO_INCREMENT PRIMARY KEY,
                                pet_id INT,
                                visit_date DATE,
                                visit_notes TEXT,
                                FOREIGN KEY (pet_id) REFERENCES Pet(pet_id) ON DELETE CASCADE
);

CREATE TABLE Diagnosis (
                           diagnosis_id INT AUTO_INCREMENT PRIMARY KEY,
                           record_id INT,
                           diagnosis_name VARCHAR(100),
                           severity_level VARCHAR(20),
                           FOREIGN KEY (record_id) REFERENCES Medical_Record(record_id) ON DELETE CASCADE
);

CREATE TABLE Treatment_Protocol (
                                    protocol_id INT AUTO_INCREMENT PRIMARY KEY,
                                    protocol_name VARCHAR(100),
                                    success_rate DECIMAL(5, 2)
);

CREATE TABLE Treatment (
                           treatment_id INT AUTO_INCREMENT PRIMARY KEY,
                           record_id INT,
                           diagnosis_id INT,
                           protocol_id INT,
                           treatment_name VARCHAR(100),
                           start_date DATE,
                           end_date DATE,
                           instructions TEXT,
                           FOREIGN KEY (record_id) REFERENCES Medical_Record(record_id) ON DELETE CASCADE,
                           FOREIGN KEY (diagnosis_id) REFERENCES Diagnosis(diagnosis_id),
                           FOREIGN KEY (protocol_id) REFERENCES Treatment_Protocol(protocol_id)
);

CREATE TABLE Treatment_Outcome (
                                   outcome_id INT AUTO_INCREMENT PRIMARY KEY,
                                   treatment_id INT,
                                   outcome_date DATE,
                                   outcome_status VARCHAR(50),
                                   follow_up TEXT,
                                   FOREIGN KEY (treatment_id) REFERENCES Treatment(treatment_id) ON DELETE CASCADE
);

CREATE TABLE Medication (
                            medication_id INT AUTO_INCREMENT PRIMARY KEY,
                            generic_name VARCHAR(100),
                            brand_name VARCHAR(100),
                            information TEXT
);

CREATE TABLE Side_Effect (
                             side_effect_id INT AUTO_INCREMENT PRIMARY KEY,
                             side_effect_name VARCHAR(100),
                             severity VARCHAR(20)
);

CREATE TABLE Medication_Side_Effect (
                                        medication_id INT,
                                        side_effect_id INT,
                                        PRIMARY KEY (medication_id, side_effect_id),
                                        FOREIGN KEY (medication_id) REFERENCES Medication(medication_id) ON DELETE CASCADE,
                                        FOREIGN KEY (side_effect_id) REFERENCES Side_Effect(side_effect_id) ON DELETE CASCADE
);

CREATE TABLE Billing_Record (
                                billing_id INT AUTO_INCREMENT PRIMARY KEY,
                                treatment_id INT,
                                total_amount DECIMAL(10, 2),
                                payment_status VARCHAR(20) DEFAULT 'pending',
                                billing_date DATE,
                                due_date DATE,
                                FOREIGN KEY (treatment_id) REFERENCES Treatment(treatment_id) ON DELETE CASCADE
);

CREATE TABLE Veterinary_Practice (
                                     practice_id INT AUTO_INCREMENT PRIMARY KEY,
                                     practice_name VARCHAR(100),
                                     practice_type VARCHAR(50)
);

CREATE TABLE Geographic_Health_Patterns (
                                            pattern_id INT AUTO_INCREMENT PRIMARY KEY,
                                            region_name VARCHAR(100)
);

CREATE TABLE Outbreak_Trend (
                                trend_id INT AUTO_INCREMENT PRIMARY KEY,
                                pattern_id INT,
                                observation_date DATE,
                                case_count INT,
                                disease_type VARCHAR(100),
                                FOREIGN KEY (pattern_id) REFERENCES Geographic_Health_Patterns(pattern_id) ON DELETE CASCADE
);

USE veterinary_clinic;
SHOW TABLES;