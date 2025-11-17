-- Asked ChatGPT to generate values

USE veterinary_clinic;

-- ===============================
-- 1) CLEAN SLATE (safe truncate)
-- ===============================
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE Billing_Record;
TRUNCATE TABLE Medication_Side_Effect;
TRUNCATE TABLE Side_Effect;
TRUNCATE TABLE Medication;

TRUNCATE TABLE Treatment_Outcome;
TRUNCATE TABLE Treatment;
TRUNCATE TABLE Treatment_Protocol;
TRUNCATE TABLE Diagnosis;
TRUNCATE TABLE Medical_Record;

TRUNCATE TABLE Appointment;
TRUNCATE TABLE Emergency_Contact;

TRUNCATE TABLE Pet;
TRUNCATE TABLE Breed;
TRUNCATE TABLE Species;

TRUNCATE TABLE Pet_Owner;

TRUNCATE TABLE User_Role;
TRUNCATE TABLE Role_Permission;
TRUNCATE TABLE Permission;
TRUNCATE TABLE Role;

TRUNCATE TABLE Account;
TRUNCATE TABLE User_Phone;

TRUNCATE TABLE Veterinarian;
TRUNCATE TABLE Registered_User;

TRUNCATE TABLE Address;
TRUNCATE TABLE User;

TRUNCATE TABLE Outbreak_Trend;
TRUNCATE TABLE Geographic_Health_Patterns;

TRUNCATE TABLE Veterinary_Practice;

SET FOREIGN_KEY_CHECKS = 1;

-- ===============================
-- 2) SEED DATA
-- ===============================

-- Base users
INSERT INTO User (tracking_id) VALUES
                                   (101), (102), (103), (104), (105), (106), (107), (108);

-- Addresses
INSERT INTO Address (street, city, state) VALUES
                                              ('123 Maple St', 'Springfield', 'IL'),
                                              ('456 Oak Ave', 'Bloomington', 'IN'),
                                              ('789 Pine Rd', 'Columbus', 'OH'),
                                              ('321 Birch Blvd', 'Madison', 'WI');

-- Registered users (map to existing User IDs 1..4)
INSERT INTO Registered_User (user_id, address_id, first_name, last_name, email, registration_date) VALUES
                                                                                                       (1, 1, 'Alice', 'Johnson', 'alice.johnson@email.com', '2023-03-10'),
                                                                                                       (2, 2, 'Bob', 'Smith', 'bob.smith@email.com', '2023-06-20'),
                                                                                                       (3, 3, 'Dr. Sarah', 'Miller', 'sarah.miller@vetclinic.com', '2022-11-15'),
                                                                                                       (4, 4, 'Dr. John', 'Carter', 'john.carter@vetclinic.com', '2022-07-05');

-- Veterinarians (subset of Registered_User)
INSERT INTO Veterinarian (user_id, license_number, license_expire, years_exp) VALUES
                                                                                  (3, 'VET-001', '2027-12-31', 8),
                                                                                  (4, 'VET-002', '2026-10-15', 12);

-- Phones
INSERT INTO User_Phone (user_id, phone_number, phone_type) VALUES
                                                               (1, '555-111-2222', 'mobile'),
                                                               (2, '555-222-3333', 'home'),
                                                               (3, '555-333-4444', 'work'),
                                                               (4, '555-444-5555', 'work');

-- Accounts
INSERT INTO Account (user_id, last_login, activation_status) VALUES
                                                                 (1, '2025-09-25 14:32:00', 'active'),
                                                                 (2, '2025-09-20 10:10:00', 'inactive'),
                                                                 (3, '2025-09-15 08:45:00', 'active'),
                                                                 (4, '2025-09-12 09:20:00', 'active');

-- Roles & permissions
INSERT INTO Role (role_type, tracking_id) VALUES
                                              ('Admin', 900),
                                              ('Veterinarian', 901),
                                              ('Pet Owner', 902);

INSERT INTO Permission (permission_name) VALUES
                                             ('View Records'),
                                             ('Edit Records'),
                                             ('Schedule Appointment'),
                                             ('Process Billing');

INSERT INTO Role_Permission (role_id, permission_id) VALUES
                                                         (1, 1),
                                                         (1, 2),
                                                         (1, 4),
                                                         (2, 1),
                                                         (2, 3),
                                                         (3, 3);

INSERT INTO User_Role (user_id, role_id) VALUES
                                             (3, 2), -- Veterinarian
                                             (4, 2),
                                             (1, 3), -- Pet Owner
                                             (2, 3);

-- Pet owners (registered users 1 & 2)
INSERT INTO Pet_Owner (owner_id) VALUES
                                     (1),
                                     (2);

-- Species & breeds
INSERT INTO Species (common_name) VALUES
                                      ('Dog'), ('Cat');

INSERT INTO Breed (species_id, breed_name) VALUES
                                               (1, 'Golden Retriever'),
                                               (1, 'Bulldog'),
                                               (2, 'Siamese'),
                                               (2, 'Persian');

-- Pets
INSERT INTO Pet (owner_id, breed_id, name, birth_date, gender) VALUES
                                                                   (1, 1, 'Buddy', '2020-04-05', 'M'),
                                                                   (1, 3, 'Whiskers', '2022-08-10', 'F'),
                                                                   (2, 2, 'Rocky', '2019-09-01', 'M');

-- Emergency contacts
INSERT INTO Emergency_Contact (owner_id, contact_name, phone_number, relationship, priority_level) VALUES
                                                                                                       (1, 'Mark Johnson', '555-999-8888', 'Spouse', 1),
                                                                                                       (2, 'Lily Smith', '555-777-6666', 'Sister', 1);

-- Appointments
INSERT INTO Appointment (pet_id, appointment_type, scheduled_date) VALUES
                                                                       (1, 'Routine Checkup', '2025-09-20 09:00:00'),
                                                                       (2, 'Vaccination', '2025-09-22 10:30:00'),
                                                                       (3, 'Dental Cleaning', '2025-09-25 11:15:00');

-- Medical records
INSERT INTO Medical_Record (pet_id, visit_date, visit_notes) VALUES
                                                                 (1, '2025-09-20', 'Healthy, routine visit.'),
                                                                 (2, '2025-09-22', 'Administered FVRCP vaccine.'),
                                                                 (3, '2025-09-25', 'Mild tartar buildup removed.');

-- Diagnoses
INSERT INTO Diagnosis (record_id, diagnosis_name, severity_level) VALUES
    (3, 'Dental Tartar', 'Mild');

-- Treatment protocols
INSERT INTO Treatment_Protocol (protocol_name, success_rate) VALUES
                                                                 ('Dental Cleaning Protocol A', 98.50),
                                                                 ('Vaccination Protocol B', 99.90);

-- Treatments
INSERT INTO Treatment (record_id, diagnosis_id, protocol_id, treatment_name, start_date, end_date, instructions) VALUES
    (3, 1, 1, 'Teeth Cleaning', '2025-09-25', '2025-09-25', 'Avoid hard food for 2 days.');

-- Treatment outcomes
INSERT INTO Treatment_Outcome (treatment_id, outcome_date, outcome_status, follow_up) VALUES
    (1, '2025-09-27', 'Recovered', 'No follow-up needed.');

-- Medications & side effects
INSERT INTO Medication (generic_name, brand_name, information) VALUES
                                                                   ('Amoxicillin', 'Amoxi-Drops', 'Antibiotic for bacterial infections'),
                                                                   ('Carprofen', 'Rimadyl', 'Pain relief for dogs');

INSERT INTO Side_Effect (side_effect_name, severity) VALUES
                                                         ('Nausea', 'Mild'),
                                                         ('Drowsiness', 'Moderate'),
                                                         ('Allergic Reaction', 'Severe');

INSERT INTO Medication_Side_Effect (medication_id, side_effect_id) VALUES
                                                                       (1, 1),
                                                                       (1, 3),
                                                                       (2, 2);

-- Billing
INSERT INTO Billing_Record (treatment_id, total_amount, payment_status, billing_date, due_date) VALUES
    (1, 120.00, 'paid', '2025-09-25', '2025-09-30');

-- Practices
INSERT INTO Veterinary_Practice (practice_name, practice_type) VALUES
                                                                   ('Happy Paws Clinic', 'General Practice'),
                                                                   ('Healthy Pets Hospital', 'Emergency');

-- Geo health patterns & trends
INSERT INTO Geographic_Health_Patterns (region_name) VALUES
    ('Midwest Region');

INSERT INTO Outbreak_Trend (pattern_id, observation_date, case_count, disease_type) VALUES
                                                                                        (1, '2025-08-15', 5, 'Canine Influenza'),
                                                                                        (1, '2025-09-01', 8, 'Canine Influenza');

INSERT INTO Address (address_id, street, city, state)
VALUES (201, '101 Test St', 'Springfield', 'CA');

INSERT INTO User (user_id, tracking_id)
VALUES (101, NULL), (102, NULL), (103, NULL);

INSERT INTO Registered_User (user_id, address_id, first_name, last_name, email, registration_date)
VALUES
    (101, 201, 'Ava',  'Ng',    'ava.ng@test.com',  '2025-01-05'),
    (102, 201, 'Ben',  'Ortiz', 'ben.ortiz@test.com','2024-09-14'),
    (103, 201, 'Cara', 'Lee',   'cara.lee@test.com','2023-06-20');

INSERT INTO Veterinarian (user_id, license_number, license_expire, years_exp)
VALUES
    (101, 'VET-001', '2026-03-15', 5),   -- should end up ACTIVE
    (102, 'VET-002', '2025-12-20', 8),   -- ~30 days out → EXPIRING_SOON (given Nov 2025)
    (103, 'VET-003', '2025-11-10', 3);   -- in the past → EXPIRED

SELECT user_id, license_number, license_expire, license_status
FROM Veterinarian
ORDER BY user_id;

-- Updated Veterinarian data due to inconsistent user_id duplicates
DELETE FROM Veterinarian WHERE user_id IN (3,4);
INSERT INTO Veterinarian (user_id, license_number, license_expire, years_exp)
VALUES
    (3, 'VET-001', '2027-12-31', 8),
    (4, 'VET-002', '2026-10-15', 12);

-- NOTE: New values from M3

-- Business Requirement #1 (Values & Testing)
ALTER TABLE Pet
ADD COLUMN age INT DEFAULT 0;

DELETE FROM Pet WHERE name = 'Max';

INSERT INTO Pet (owner_id, breed_id, name, birth_date, gender)
VALUES(1, 1, 'Max', '2020-03-15', 'M');

SELECT name, birth_date, age FROM Pet WHERE name = 'Max';

UPDATE Pet SET birth_date = '2018-01-01' WHERE name = 'Max';
SELECT name, birth_date, age FROM Pet WHERE name = 'Max';

-- Business Requirement #2 (Values & Testing)
-- 1. Alter Appointment table
ALTER TABLE Appointment
ADD COLUMN status ENUM('scheduled', 'attended', 'no-show') DEFAULT 'scheduled';

ALTER TABLE Billing_Record
MODIFY COLUMN treatment_id INT NULL;

ALTER TABLE Billing_Record
ADD COLUMN owner_id INT,
ADD FOREIGN KEY (owner_id) REFERENCES Pet_Owner(owner_id) ON DELETE CASCADE;

-- Changing column name for consistency. Causing errors. Will look at later
# ALTER TABLE Appointment
# CHANGE COLUMN scheduled_date scheduled_datetime DATETIME;
SELECT * FROM Appointment;

INSERT INTO Appointment (pet_id, appointment_type, scheduled_datetime, status)
VALUES (1, 'Annual Checkup', '2024-11-10', 'scheduled');

INSERT INTO Appointment (pet_id, appointment_type, scheduled_datetime, status)
VALUES (2, 'Emergency Visit', '2024-11-12', 'scheduled');

UPDATE Appointment
SET status = 'attended'
WHERE appointment_id = LAST_INSERT_ID();

SELECT * FROM Billing_Record
WHERE owner_id = (SELECT owner_id FROM Pet WHERE pet_id = 1);

SELECT * FROM Billing_Record
WHERE treatment_id IS NULL;

-- Business Requirement #3 (Values & Testing)
ALTER TABLE Medication
ADD COLUMN in_stock BOOLEAN NOT NULL DEFAULT TRUE,
ADD COLUMN quantity_in_stock INT NOT NULL DEFAULT 0;

ALTER TABLE Medication
DROP COLUMN in_stock,
ADD COLUMN in_stock BOOLEAN GENERATED ALWAYS AS (quantity_in_stock > 0) STORED;

INSERT INTO Medication (generic_name, brand_name, quantity_in_stock)
VALUES ('Amoxicillin', 'Amoxivet', 0);

UPDATE Medication
SET quantity_in_stock = 25
WHERE generic_name = 'Amoxicillin';

SELECT medication_id, generic_name, quantity_in_stock, in_stock
FROM Medication;

-- Business Requirement #4 (Values & Testing)
ALTER TABLE Veterinarian
ADD COLUMN license_status ENUM('active', 'expired', 'expiring-soon') DEFAULT 'active';

-- Testing (user_id 3 & 4 already exists from before)
INSERT INTO Veterinarian (user_id, license_number, license_expire, years_exp)
VALUES
    (1, 'VET-001', '2027-12-31', 8),
    (2, 'VET-002', '2026-10-15', 12),
    (3, 'VET-003', '2026-03-15', 5);

/* Ran into foreign key constraint error: (Cannot add or update a child row) when inserting into
   Veterinarian. This happened because the user_id values did not exist in Registered_User,
   which is required due to the Foreign key constraint. Resolved by ensuring that matching
   Registered_User entries were created first
*/
UPDATE Veterinarian SET license_number = 'VET-001A' WHERE user_id = 101;
UPDATE Veterinarian SET license_number = 'VET-002A' WHERE user_id = 102;

-- Business Requirement #5 (Values & Testing)
ALTER TABLE Emergency_Contact
ADD COLUMN is_authorized_for_medical BOOLEAN NOT NULL DEFAULT FALSE,
ADD COLUMN distance_from_clinic DECIMAL(6, 2) NULL;

-- Testing
INSERT INTO Emergency_Contact(owner_id, contact_name, phone_number, relationship, distance_from_clinic)
VALUES (1, 'Jane Doe', '555-395-1111', 'Friend', 4.5);

-- Business Requirement #6 (Values & Testing)
ALTER TABLE Account
ADD COLUMN deactivation_date DATETIME NULL;

-- Values not set yet
INSERT INTO Appointment (pet_id, appointment_type, scheduled_datetime, status)
VALUES (1, 'Routine Checkup', '2024-01-01 09:00:00', 'scheduled');

INSERT INTO Appointment(pet_id, appointment_type, scheduled_datetime, status)
VALUES (1, 'Routine Checkup', DATE_ADD(NOW(), INTERVAL 2 DAY), 'scheduled');

INSERT INTO Appointment (pet_id, appointment_type, scheduled_datetime, status)
VALUES (2, 'Emergency Visit', '2024-03-01 12:00:00', 'attended');

-- Business Requirement #7 (Values & Testing)
CALL categorize_pets_and_first_visit(1);
CALL categorize_pets_and_first_visit(2);
CALL categorize_pets_and_first_visit(3);


INSERT INTO Species (species_id, common_name)
VALUES
    (1, 'Dog'),
    (2, 'Cat');

INSERT INTO Breed (breed_id, species_id, breed_name)
VALUES
    (1, 1, 'Labrador'),
    (2, 1, 'Poodle'),
    (3, 2, 'Siamese'),
    (4, 2, 'Persian');

-- Puppy (<1 year)
INSERT INTO Pet (owner_id, breed_id, name, birth_date, gender)
VALUES (1, 1, 'Scout', '2025-07-20', 'M');

-- Senior Dog
INSERT INTO Pet (owner_id, breed_id, name, birth_date, gender)
VALUES (1, 1, 'Bailey', '2015-06-01', 'F');

-- Kitten
INSERT INTO Pet (owner_id, breed_id, name, birth_date, gender)
VALUES (2, 3, 'Nori', '2025-04-10', 'F');

-- Senior Cat
INSERT INTO Pet (owner_id, breed_id, name, birth_date, gender)
VALUES (2, 3, 'Mochi', '2014-03-05', 'M');

-- Adult Dog
INSERT INTO Pet (owner_id, breed_id, name, birth_date, gender)
VALUES (1, 2, 'Ranger', '2021-05-11', 'M');

-- Business Requirement #8 (Values & Testing)
ALTER TABLE Pet
ADD COLUMN deceased_date DATE NULL;

ALTER TABLE Medical_Record
ADD COLUMN status ENUM('open', 'closed') DEFAULT 'open';

ALTER TABLE Treatment
ADD COLUMN status ENUM('active', 'closed') DEFAULT 'active';

CALL mark_pet_deceased(1, CURDATE());

INSERT INTO Treatment (treatment_id, record_id, diagnosis_id, protocol_id, treatment_name, start_date, end_date, instructions, status)
VALUES (101, 1, NULL, NULL, 'Post-visit vitamins', '2025-09-20', NULL, 'Daily for 10 days', 'active'),
       (102, 2, NULL, NULL, 'FVRCP booster plan', '2025-09-22', NULL, 'Follow-up in 1 year', 'active'),
       (103, 3, NULL, NULL, 'Dental home care kit', '2025-09-25', NULL, 'Brush weekly', 'closed');

-- Business Requirement #9 (Values & Testing)
ALTER TABLE Appointment
ADD COLUMN actual_start_time TIME NULL,
ADD COLUMN actual_end_time TIME NULL,
ADD COLUMN scheduled_duration_min INT DEFAULT 30;

ALTER TABLE Appointment
ADD COLUMN actual_start DATETIME NULL,
ADD COLUMN actual_end DATETIME NULL;

ALTER TABLE Appointment
DROP COLUMN actual_start_time,
DROP column actual_end_time;

UPDATE Appointment
SET status = 'completed',
    actual_start = '2024-11-12 10:00:00',
    actual_end = '2024-11-12 10:18:00'
WHERE appointment_id = 5;

UPDATE Appointment
SET status = 'completed',
    actual_start = '2025-12-17 09:00:00',
    actual_end = '2025-12-17 09:28:00'
WHERE appointment_id = 6;

UPDATE Appointment
SET status = 'completed',
    actual_start = '2025-12-17 10:00:00',
    actual_end = '2025-12-17 10:42:00'
WHERE appointment_id = 7;

UPDATE Appointment
SET status = 'completed',
    actual_start = '2025-12-17 11:00:00',
    actual_end = '2025-12-17 11:35:00'
WHERE appointment_id = 8;

CALL calculate_avg_visit();

-- Business Requirement #10 (Values & Testing)
ALTER TABLE Diagnosis
ADD COLUMN is_cross_transmissible BOOLEAN DEFAULT FALSE;

UPDATE Diagnosis SET is_cross_transmissible = TRUE
WHERE diagnosis_name IN ('Ringworm', 'Rabies', 'Giardia', 'Kennel Cough');

INSERT INTO Medical_Record (pet_id, visit_date, visit_notes)
VALUES (1,CURDATE(), 'Lesions noted: Likely ringworm');

INSERT INTO Diagnosis (record_id, diagnosis_name, severity_level, is_cross_transmissible)
VALUES (4, 'Ringworm', 'moderate', TRUE);

SHOW TRIGGERS LIKE 'Appointment';
SHOW CREATE TRIGGER no_show_fee;