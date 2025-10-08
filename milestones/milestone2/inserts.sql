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
(3, 'VET-12345', '2027-12-31', 8),
(4, 'VET-67890', '2026-10-15', 12);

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

SELECT *
FROM Appointment;