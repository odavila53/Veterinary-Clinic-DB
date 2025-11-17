/* Business Requirement #1

1. Automatic Pet Age Calculator

   - Purpose: Calculate and maintain accurate pet ages for medical decision-making
              and treatment planning

   - Description: Pet age information is needed for numerous medical decisions including
                  medication dosing, vaccine schedules, and age appropriate treatment
                  recommendations. The system should automatically calculate and store
                  the pet age, updating it as time passes to ensure veterinarians always
                  have current information

   - Challenge: Since pet age changes over time, the stored value will become outdated.
                The system could either calculate the age every time its accessed, or
                periodically updated the stored age values. Recalculating age for thousands
                of pets on every query would be inefficient. Make sure to account for leap
                years pet birthdays (optional?)

   - Assumptions:
            1. Every pet should have a valid birthday in birth_date
            2. Age should be measured in years
            3. Fractional ages should be truncated (aka rounded up)
            4. Age should be recalculated when birth_date is inserted/updated

   - Implementation Plan:
            1. Add age column to Pet table to store age value
            2. Create function to calculate age from birth_date
            3. Create trigger to set age when a new pet is inserted
            4. Create trigger to recalculate age if birth_date changes/updates
            5. Example usage with inserts & updates
*/

-- 2. Calculating Pet age
DELIMITER $$

DROP FUNCTION IF EXISTS pet_age_calculation;
CREATE FUNCTION pet_age_calculation(birthDate DATE)
RETURNS INT
-- DETERMINISTIC: Always return the same output for a given input
DETERMINISTIC -- Got error: 'Function has none of DETERMINISTIC, NO SQL, or READS SQL DATA'
BEGIN
    DECLARE petAge INT;

    IF birthDate > CURDATE() THEN
        RETURN 0;
    END IF;

    SET petAge = YEAR(CURDATE()) - YEAR(birthDate);
    -- If the month of today is before the month of the pet birthday -> Hasn't happened yet
    -- If it's the same month, but today's day is before the pet birthday -> Hasn't happened yet
    IF (MONTH(CURDATE()) < MONTH(birthDate)) OR
       (MONTH(CURDATE()) = MONTH(birthDate) AND DAY(CURDATE()) < DAY(birthDate)) THEN
        SET petAge = petAge - 1;
    END IF;

RETURN petAge;

END $$

DELIMITER ;

-- 3. Setting the pet age using BEFORE since we want to assign the age before the new row is written
DELIMITER $$

DROP TRIGGER IF EXISTS set_pet_age;
CREATE TRIGGER set_pet_age
BEFORE INSERT ON Pet
FOR EACH ROW
BEGIN
    -- If a birthdate is provided, calculate the set the pets age using pet_age_calc function
    IF NEW.birth_date IS NOT NULL THEN
        SET NEW.age = pet_age_calculation(NEW.birth_date);
    END IF;

END $$

DELIMITER ;

-- 4.
DELIMITER $$

DROP TRIGGER IF EXISTS update_pet_age;
CREATE TRIGGER update_pet_age
BEFORE UPDATE ON Pet
FOR EACH ROW
BEGIN
    -- If pets birthdate is provided and has changed, update the pets age using function
    IF NEW.birth_date IS NOT NULL AND NEW.birth_date <> OLD.birth_date THEN
        SET NEW.age = pet_age_calculation(NEW.birth_date);
    END IF;
END $$

DELIMITER ;

-- Example usage in insert.sql

/* Business Requirement #2

2. Overdue Appointment Cancellation

   - Purpose: Automatically mark appointments as "no-show" and charge a no show fee to maintain
              accurate scheduling records, track attendance, and charge the pet owner if no
              call/message was given ahead of time.

   - Description: When appointments are scheduled but the scheduled date passes without it being
                  marked as either "completed" or "cancelled", it maintains that scheduled status.
                  This could cause confusion in the scheduling system, as it makes it appear that
                  the time slots are still occupied and prevents accurate tracking of client
                  attendance. The system should automatically identify appointments whose scheduled
                  time has passed and update them to "no-show" while charging an additional late fee

   - Challenge: The system needs to regularly check for overdue appointments without impacting DB
                performance. It must distinguish between appointments that are scheduled, attended,
                or if it's a no show. If it's a no-show, it must automatically create billing records
                for no show fees, which requires coordination between the Appointment and
                Billing_Record Table. The no show fee must be linked to the pet owner who missed
                the appointment

   -- Assumptions:
            1. Appointments should have 3 status values: 'scheduled', 'attended', 'no-show'
            2. Only appointments with status 'scheduled' should be automatically changed
            3. Appointments are considered overdue if scheduled_datetime is in the past
            4. No-show fee is $30.00 (DECIMAL)
            5. No-show fee will be added to the pet owner's billing record
            6. Staff should be able to override no-show status if pet owner actually attended

    -- Implementation Plan:
            1. Add appointment_status to the Appointment table with appropriate values
                (Note: Values will use ENUM for multiple values)
            2. No-show fees amount will be $25.00
                (Note: fee values will use DECIMAL)
            3. Create a stored procedure to identify overdue scheduled appointments, update their
               status to 'no-show'. For every no-show, create or update a billing record for the
               pet owner and add the no-show fee to the pet owner's bill (billing record)
            4. Create a daily scheduled event that runs at the end of the day (midnight) to
               execute the procedure
            5. The procedure should return a count of appointments marked and fees charged
            6. Provide example usage with test appointments
*/

DELIMITER $$

DROP PROCEDURE IF EXISTS appointment_status;
CREATE PROCEDURE appointment_status()
BEGIN

    DECLARE appointments_marked INT;

    -- Update all overdue scheduled appointments to no-show
    UPDATE Appointment
    SET status = 'no-show'
    WHERE status = 'scheduled' AND scheduled_datetime < NOW();

    -- Get the count of all updated appointments. Return count for logging
    SET appointments_marked = ROW_COUNT();
    SELECT appointments_marked AS no_show_count;

END $$

DELIMITER ;

-- Create Trigger to automatically charge no-show fee
DELIMITER $$

DROP TRIGGER IF EXISTS no_show_fee;
CREATE TRIGGER no_show_fee
-- Status change happens during an UPDATE operation
AFTER UPDATE ON Appointment
FOR EACH ROW
BEGIN
    DECLARE OwnerID INT;
    DECLARE BillingID INT;
    -- If status on Appointment table = 'no-show'
    IF NEW.status = 'no-show' AND OLD.status != 'no-show' THEN
        SELECT owner_id INTO OwnerID
        FROM Pet
        WHERE pet_id = NEW.pet_id;

    -- Check if billing record exists
    SELECT billing_id INTO BillingID
    FROM Billing_Record
    WHERE owner_id = OwnerID AND payment_status = 'unpaid'
    LIMIT 1;

    IF BillingID IS NOT NULL THEN
        -- Add to existing bill
        UPDATE Billing_Record
        SET total_amount = total_amount + 25.00
        WHERE billing_id = BillingID;
        ELSE
            -- Create a new bill
            INSERT INTO Billing_Record(treatment_id, owner_id, total_amount, billing_date, due_date, payment_status)
            VALUES (NULL, OwnerID, 25.00, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 30 DAY), 'unpaid');
    END IF;

END IF;

END $$

DELIMITER ;

-- Create daily event to run at midnight
DELIMITER $$

DROP EVENT IF EXISTS daily_appointment_check;
CREATE EVENT daily_appointment_check
ON SCHEDULE EVERY 1 DAY
STARTS (CURDATE() + INTERVAL 1 DAY) -- Starts at midnight
DO
BEGIN
    CALL appointment_status();
END $$

DELIMITER ;

/* Business Requirement #3

3. Medication Stock Tracking

   - Purpose: Check on medications that are either in stock, out of stock, or close to being
              out of stock. Automatically check levels and alert veterinarians/staff when
              stock falls below minimum thresholds

   - Problem: Veterinary practices often run out of medications due to medication usage not
              being tracked automatically checking stock manually can be time-consuming,
              no alerts are made when stock levels are low. These problems can cause issues
              for pets who need the treatment. Examples are treatment delays some pets might
              not be able to get proper treatment, have to wait for treatment which can cause
              potential health risks

   - Challenge: Must update stock levels in real-time since medications are needed for treatments.
                We need to track the usage rates for increasing/decreasing stock. We need to distinguish
                between different types of medications (pills, doses, mL, etc)

   - Assumptions:
            1. Each medication has a quantity field that tracks the current inventory
            2. Each medication has a minimum stock value for alerts
            5. Reports should be made to check stock/usage
            6. System should report/warn when trying to use medication with insufficient stock

   - Implementation Plan:
            1. Modify Medication table and add column:
                - in_stock BOOLEAN
               - quantity_in_stock INT
            2. Create trigger for when quantity_in_stock is updated, set in_stock to TRUE if its > 0,
               FALSE otherwise
*/

-- Changed 1 & 0 to YES & NO since its easier to read
SELECT medication_id, generic_name, quantity_in_stock,
    IF (in_stock, 'YES', 'NO') AS in_stock_status
FROM Medication;

DELIMITER $$

DROP TRIGGER IF EXISTS medication_stock;
CREATE TRIGGER medication_stock
BEFORE UPDATE on Medication
FOR EACH ROW
BEGIN
    IF NEW.quantity_in_stock > 0 THEN
        SET NEW.in_stock = TRUE;
    ELSE
        SET NEW.in_stock = FALSE;
    END IF;

END $$

DELIMITER ;

/* Business Requirement #4

4. Verify Veterinarian License Status

    - Purpose: Ensure that all veterinarians operating in a clinic has an active and valid license.
               Automatically verify license expiration dates and alert staff/administrators when
               a license is expired or nearing expiration to prevent unlicensed practice

    - Problem: Veterinary practices can unintentionally assign appointments or treatments to
               veterinarians with expired licenses. License checks are sometimes overlooked or
               is time-consuming, which can lead to potential legal and ethical risks, regulatory
               violations, and delays in patient care

   - Challenge: Must ensure license validation occurs automatically and in real-time. The system
                must also handle upcoming expirations, notifying staff in advance, and prevent
                expired-license veterinarians from being scheduled.

   - Assumptions:
            1. Each veterinarian record contains a license_expire date field
            2. The system must have access to the current date for validation
            3. A veterinarian can only be assigned to treatments or appointments if their
               license is active
            4. Alerts need to be generated to alert expiring license (e.g. within 30 days)
            5. License status (active/inactive) can be stored or derived from license_expire

   - Implementation Plan:
            1. Use the Veterinarian table to ensure:
                - license_expire DATE exists
                - Create column 'license_status' ENUM should have values: 'active', 'expired', 'expiring-soon'
            2. Create trigger that automatically checks each veterinarians license_expire date:
                - Set license_expire to 'active' if license_expire > current date
                - Set license_expire to 'expired' if license_expire <= current date
                - Set license_expire to 'expiring-soon' if its within 30 days
            3. Prevent veterinarians with license_status = 'expired' from being assigned to new
               appointments or assign treatments
            4. Create scheduled event to alert staff/administrators when a license is expiring or expired
            5. Add test values
*/

DELIMITER $$

DROP TRIGGER IF EXISTS check_veterinarian_license_status;
CREATE TRIGGER check_veterinarian_license_status
BEFORE INSERT ON Veterinarian
FOR EACH ROW
BEGIN
    IF NEW.license_expire <= CURDATE() THEN
        SET NEW.license_status = 'expired';
    ELSEIF NEW.license_expire <= DATE_ADD(CURDATE(), INTERVAL 30 DAY) THEN
        SET NEW.license_status = 'expiring-soon';
    ELSE
        SET NEW.license_status = 'active';
    END IF;
END $$

DELIMITER ;

DELIMITER $$

DROP EVENT IF EXISTS update_veterinarian_status;
CREATE EVENT update_veterinarian_status
ON SCHEDULE EVERY 1 MONTH
STARTS (DATE_FORMAT(DATE_ADD(CURDATE(), INTERVAL 1 MONTH), '%Y-%m-01 00:00:00') + INTERVAL 0 DAY)
DO
BEGIN
    -- Update all vet statuses
    UPDATE Veterinarian
    SET license_status = CASE
        WHEN license_expire <= CURDATE() THEN 'expired'
        WHEN license_expire <= DATE_ADD(CURDATE(), INTERVAL 30 DAY) THEN 'expiring-soon'
        ELSE 'active'
    END;

END $$

DELIMITER ;

/* Business Requirement #5

5. Emergency Contact Priority

   - Purpose: Automatically manage and prioritize multiple emergency contacts based on availability,
              relationship type, distance, and time of day to ensure the fastest possible contact
              during pet emergencies

   - Problem: During pet emergencies, staff can waste valuable time trying multiple contacts with
              no answer, calling outdated numbers, or reaching the wrong person. This delays critical
              care decisions and increases stress for all parties involved

   - Challenges: We have to handle contacts with potential time-zone differences and work schedules,
                 track contact attempt success rate on past emergencies, and maintain legal authorization
                 for medical decisions

   - Assumptions:
            1. Emergency_Contact table can store multiple contacts per pet
            2. User_Phone can include multiple phone types (mobile, work, home, etc.)
            3. Pet_Owner relationship defines legal decision-making authority

   - Implementation Plan:
            1. Modify the Emergency_Contact table to add columns:
                - priority_level INT
                - is_authorized_for_medical BOOLEAN
                - distance_from_clinic (will be in miles) DECIMAL
                - relationship ENUM
            2. Create trigger to limit its value so it stays consistent. 'relationship' is set
               to VARCHAR, so it's easier to keep it instead of changing its value type
            2. Create function to calculate the distance between the clinic and emergency contact
            3. Create trigger to update distance when emergency contact is added/address changes
            4. Create procedure to sort the emergency contacts sorted by urgency level
*/

DELIMITER $$

DROP TRIGGER IF EXISTS emergency_contact_relationship;
CREATE TRIGGER emergency_contact_relationship
BEFORE INSERT ON Emergency_Contact
FOR EACH ROW
BEGIN
    -- Determine what values are valid relationship types. If not display error message
    IF NEW.relationship NOT IN (
        'Owner', 'Friend', 'Relative', 'Co-Worker', 'Pet Sitter',
        'Spouse', 'Partner', 'Neighbor', 'Other'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid relationship type. Must be a approved relationship';
    END IF;

END $$

DELIMITER ;

DELIMITER $$

DROP FUNCTION IF EXISTS calculate_distance_from_clinic;
CREATE FUNCTION calculate_distance_from_clinic(emergency_address_id INT)
RETURNS DECIMAL(5,2)
DETERMINISTIC
BEGIN

    DECLARE distance DECIMAL(5, 2);

    SELECT distance_from_clinic INTO distance
    FROM Emergency_Contact
    WHERE contact_id = emergency_address_id;

    RETURN distance;

END $$

DELIMITER ;

DELIMITER $$

DROP TRIGGER IF EXISTS set_emergency_contact_defaults;
CREATE TRIGGER set_emergency_contact_defaults
BEFORE INSERT ON Emergency_Contact
FOR EACH ROW
BEGIN
    -- Setting priority levels based on relationship, if not already specified
    IF NEW.priority_level IS NULL THEN
        SET NEW.priority_level = CASE NEW.relationship
            -- What if it's capitalized? Add edge case later
            WHEN 'Owner' THEN 1
            WHEN 'Spouse' THEN 1
            WHEN 'Friend' THEN 2
            WHEN 'Partner' THEN 2
            WHEN 'Relative' THEN 2
            WHEN 'Pet Sitter' THEN 3
            WHEN 'Co-Worker' THEN 4
            WHEN 'Neighbor' THEN 4
            WHEN 'Other' THEN 4
            ELSE 5
    END;
    END IF;

END $$

DELIMITER ;

DELIMITER $$

DROP TRIGGER IF EXISTS emergency_contact_authorization;
CREATE TRIGGER emergency_contact_authorization
BEFORE INSERT ON Emergency_Contact
FOR EACH ROW
BEGIN
    -- Owners and spouses are authorized for medical decisions
    IF NEW.relationship IN ('Owner', 'Spouse', 'Partner') THEN
        SET NEW.is_authorized_for_medical = TRUE;
    ELSE
        SET NEW.is_authorized_for_medical = FALSE;
    END IF;
END $$

DELIMITER ;

/* Business Requirement #6

6. Deactivate inactive accounts

   - Purpose: Automatically set old, unused accounts to inactive so only current users retain
              access and staff lists stay clean and efficient

   - Problem: Accounts can linger in an active status when nobody logs in for months or if they
              haven't had an appointment for a months on end. It creates risks if credentials
              ever get leaked, exposing the users information

   - Challenges: When to determine if an account is inactive (no appointments, no logins, no payments)
                 Avoiding deactivation of accounts with outstanding balances, and providing a way
                 to reactivate the account if the user chooses too. Optional: Deactivate when
                 pets are deceased?

   - Assumptions:
            1. The Account table can track last activity date
            2. Registered_User table controls the login access
            3. Pet table tracks deceased pets

   - Implementation Plan:
            1. Modify the Account table and add columns:
                - deactivation_date DATETIME (for records)
            2. Create trigger that updates the last activity on appointment
            3. Create function that checks is the account is inactive
            4. Create procedure for reactivation steps
*/

DELIMITER $$

DROP TRIGGER IF EXISTS update_account_activity;
CREATE TRIGGER update_account_activity
AFTER INSERT ON Appointment
FOR EACH ROW
BEGIN
    /* Start an update on the Account table. a is an alias to reference the table
    Inner-join the Pet table (aliased p) to the update. Match whatever pet whose pet_id
    equals NEW.pet_id from the inserted Appointment row. Join the Pet_Owner table (aliased po)
    to find the owner tied to that pet. Set the last login column on the matched Account rows
    to the current timestamp
    */
    UPDATE Account a
    JOIN Pet p ON p.pet_id = NEW.pet_id
    JOIN Pet_Owner po ON po.owner_id = p.owner_id
    SET a.last_login = NOW()
    WHERE a.user_id = po.owner_id;
END $$

DELIMITER ;

DELIMITER $$

DROP FUNCTION IF EXISTS is_account_active;
CREATE FUNCTION is_account_active(p_account_id INT)
RETURNS BOOLEAN
NOT DETERMINISTIC
BEGIN
    DECLARE account_status VARCHAR(20);
    DECLARE last_stamp DATETIME;

    SELECT activation_status, last_login
    INTO account_status, last_stamp
    FROM Account
    WHERE account_id = p_account_id;

    -- If status is already inactive set to TRUE
    IF account_status = 'inactive' THEN
        RETURN TRUE;
    END IF;

    IF last_stamp IS NULL THEN
        RETURN TRUE;
    END IF;

    IF last_stamp < (NOW() - INTERVAL 180 DAY) THEN
        RETURN TRUE;
    END IF;

    RETURN FALSE;

END $$

DELIMITER ;

DELIMITER $$

DROP PROCEDURE IF EXISTS reactivate_account;
CREATE PROCEDURE reactivate_account(IN p_account_id INT)
BEGIN

    UPDATE Account
    SET activation_status = 'active',
        last_login = NOW(),
        deactivation_date = NULL
    WHERE account_id = p_account_id;

    SELECT 'Account reactivated' AS status, p_account_id AS account_id;
END $$

DELIMITER ;

-- Remember to set values later

/* Business Requirement #7

7. Auto-Categorize New Pets & First Appointment

   - Purpose: When a new pet is registered, automatically create an appropriate wellness appointment
              (Puppy/Kitten, Adult, Senior) so staff don't forget first-visit care and owners
              get a clear next step

   - Problem: When a pet is registered, they need their first checkup to determine their care. Staff
              must remember to schedule a first appointment manually. Sometimes errors and made and
              inconsistent, especially for puppies/kittens and seniors who need earlier check-ins

   - Challenges: Categorize the pet by age, avoid duplicate auto appointments if staff already
                 created one, deriving species from the pet's breed at insert time

   - Assumptions: For dogs: less than 1 year = Puppy, more than 7 years = Senior, other categorize
                  them as adults. For cats: less than 1 year = Kitten, more than 8 years = Senior,
                  otherwise categorize them as an adult. If the pets birth_date is NULL, treat as
                  Adult. Only auto-schedule if there's no future appointment already for that pet
                  For future appointments: Puppy/Kitten/Senior = 14 days, Adult = 30 days

   - Implementation Plan:
            1. Create procedure with variables that get the species name, age, appointment type
               days until appointment, and if it's a dog or cat, pet birth, and breedId
 */
DELIMITER $$

DROP PROCEDURE IF EXISTS categorize_pets_and_first_visit;
CREATE PROCEDURE categorize_pets_and_first_visit(IN p_pet_id INT)
BEGIN

    DECLARE speciesName VARCHAR(50);
    DECLARE speciesAge INT;
    DECLARE appointmentType VARCHAR(50);
    DECLARE daysUntilAppointment INT;
    DECLARE isDog BOOLEAN DEFAULT FALSE;
    DECLARE isCat BOOLEAN DEFAULT FALSE;
    DECLARE petBirth DATE;
    DECLARE breedId INT;

    -- Find species from Breed
    SELECT breed_id, birth_date
    INTO breedId, petBirth
    FROM Pet
    WHERE pet_id = p_pet_id
    LIMIT 1;

    SELECT s.common_name
    INTO speciesName
    FROM Breed b
    JOIN Species s ON s.species_id = b.species_id
    WHERE b.breed_id = breed_id
    LIMIT 1;

    IF speciesName IS NOT NULL THEN
        SET isDog = (UPPER(speciesName) LIKE '%DOG' OR UPPER(speciesName) LIKE '%CANINE');
        SET isCat = (UPPER(speciesName) LIKE '%CAT' OR UPPER(speciesName) LIKE '%FELINE');
    END IF;

    -- Compute age using pet_age_calculation() function
    IF petBirth IS NULL THEN
        SET speciesAge = 2;
    ELSE
        SET speciesAge = pet_age_calculation(petBirth);
    END IF;

    -- Choose appointment type + days out
    IF isDog THEN
        IF speciesAge < 1 THEN
            SET appointmentType = 'Puppy Wellness';
            SET daysUntilAppointment = 14;
        ELSEIF speciesAge >= 7 THEN
            SET appointmentType = 'Senior Canine Wellness';
            SET daysUntilAppointment = 14;
        ELSE
            SET appointmentType = 'Adult Canine Wellness';
            SET daysUntilAppointment = 30;
        END IF;

    ELSEIF isCat THEN
        IF speciesAge < 1 THEN
            SET appointmentType = 'Kitten Wellness';
            SET daysUntilAppointment = 14;
        ELSEIF speciesAge >= 8 THEN
            SET appointmentType = 'Senior Feline Wellness';
            SET daysUntilAppointment = 14;
        ELSE
            SET appointmentType = 'Adult Feline Wellness';
            SET daysUntilAppointment = 30;
        END IF;

    ELSE
        SET appointmentType = 'General Wellness';
        SET daysUntilAppointment = 30;
    END IF;

    -- Only create if there is no existing future appointment
    IF NOT EXISTS (
        SELECT 1
        FROM Appointment
        WHERE pet_id = p_pet_id AND scheduled_datetime >= CURDATE()
    ) THEN
        INSERT INTO Appointment (pet_id, appointment_type, scheduled_datetime, status)
        VALUES (p_pet_id, appointmentType, DATE_ADD(CURDATE(), INTERVAL daysUntilAppointment DAY), 'scheduled');
    END IF;
END $$

DELIMITER ;

/* Business Requirement #8

8. Pet Deceased Handling

   - Purpose: Automatically close all open medical records and cancel future appointments when
              a pet is marked as deceased to prevent inappropriate communications to
              grieving owners

   - Problem: When a pet dies, staff must manually close multiple records and cancel appointments.
              Missing any updates can lead to automated reminder calls for deceased pets, causing
              distress to grieving owners

   - Challenge: Find all related records that need closing, Prevent future appointments from being
                scheduled, maintain historical records for legal purposes

   - Assumptions:
            1. Pet table has a deceased_date column
            2. Medical_Record and Treatment tables have status fields
            3. Appointment table tracks scheduled visits

   - Implementation Plan:
            1. Modify tables Pet, Medical Record, Treatment. Add columns:
                - deceased_date DATE
                - status ENUM (Medical_Record)
                - status ENUM (Treatment)
            2. Create trigger for when a pet is marked deceased
            3. Create trigger to prevent new appointments for deceased pets
            4. Create procedure to mark pet as deceased
*/

DELIMITER $$

DROP TRIGGER IF EXISTS handle_pet_deceased;
CREATE TRIGGER handle_pet_deceased
AFTER UPDATE ON Pet
FOR EACH ROW
BEGIN

    IF OLD.deceased_date IS NULL AND NEW.deceased_date IS NOT NULL THEN
        /* The UPDATE statements were modified to qualify all 'status' columns with their table
           aliases to remove errors with multiple tables share a 'status' column
         */
        UPDATE Medical_Record mr
        SET mr.status = 'closed'
        WHERE mr.pet_id = NEW.pet_id AND mr.status = 'open';

    -- Close all treatments
    UPDATE Treatment t
    JOIN Medical_Record mr ON mr.record_id = t.record_id
    SET t.status = 'closed'
    WHERE mr.pet_id = NEW.pet_id AND t.status = 'active';

    END IF;
END $$

DELIMITER ;

DELIMITER $$

DROP TRIGGER IF EXISTS block_deceased_pet_appointments;
CREATE TRIGGER block_deceased_pet_appointments
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN

    DECLARE pet_deceased DATE;

    SELECT deceased_date INTO pet_deceased
    FROM Pet
    WHERE pet_id = NEW.pet_id;

    IF pet_deceased IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot schedule appointment for deceased pet';
    END IF;
END $$

DELIMITER ;

DELIMITER $$

DROP PROCEDURE IF EXISTS mark_pet_deceased;
CREATE PROCEDURE mark_pet_deceased(IN p_pet_id INT, IN p_deceased_date DATE)
BEGIN

UPDATE Pet
SET deceased_date = p_deceased_date
WHERE pet_id = p_pet_id;

SELECT 'Pet marked as deceased and all records closed' AS status;
END $$

DELIMITER ;

/* Business Requirement #9

9. Average Visit Duration Report

   - Purpose: Calculate and report the average appointment duration for each veterinarian to
              optimize scheduling, identify efficiency patterns, and ensure appropriate time
              allocation for different appointment types

   - Problem: Clinics often schedule appointments using standard time blocks without knowing
              how long veterinarians actually spend with patients. Some vets may consistency run over,
              causing delays and client frustration, while others may finish early, leaving
              valuable appointment slots underutilized

   - Challenges: Track actual visit duration compared to scheduled appointment duration. Account
                 for different appointment types (Ex. surgery vs checkup). Identify patterns
                 that affect clinic efficiency

   - Assumptions:
            1. Appointment Table has start and end times or duration
            2. Different appointment types take different amounts of time
            3. Veterinarian efficiency varies by experience and specialty

   - Implementation Plan:
            1. Modify Appointment table and add columns:
                - actual_start_time TIME
                - actual_end_time TIME
                - scheduled_duration_min INT
            2. Create procedure to calculate average visit duration per veterinarian
            3.

*/

DELIMITER $$

DROP PROCEDURE IF EXISTS calculate_avg_visit;
CREATE PROCEDURE calculate_avg_visit()
BEGIN

    SELECT appointment_type, COUNT(*) AS total_appointments,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, actual_start, actual_end)), 1) AS avg_duration_min,
    ROUND(AVG(scheduled_duration_min), 1) AS avg_scheduled_min,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, actual_start, actual_end)) - AVG(scheduled_duration_min), 1) AS avg_overtime_min
    FROM Appointment
    WHERE status IN ('attended', 'completed') AND actual_start IS NOT NULL AND actual_end IS NOT NULL
    GROUP BY appointment_type
    ORDER BY avg_duration_min DESC;
END $$

DELIMITER ;

/* Business Requirement #10

10. Cross-Species Disease Transmission Alert System

   - Purpose: Detect when the same disease appears across multiple species within a recent window,
              so staff can properly and quickly come up with solutions to stop the transmissions
              from affect other animals. Some solutions include isolation guidance, owner education
              sanitation, etc.

   - Problem: There are diseases (like ringworm, rabies, other parasites) that can transmit between
              dogs, cats, and other species in the same home. Without any proper alerts, other pets
              in the household or even within the area of the clinic are at risk of infection

   - Challenge: Identify which diseases can spread between species, find all pets in the same
                household that may be infected, generate timely alerts for consistent updates

   - Assumptions:
            1. Diagnosis table tracks disease names
            2. Pet_Owner links all pets in a household
            3. Some diseases can be marked as cross-species transmissible

   - Implementation Plan:
            1. Modify table Diagnosis and add column:
                - is_cross_species_transmissible BOOLEAN
            2. Create procedure to check for at risk pets
            3. Create trigger to auto check when diagnosis is made

*/

DELIMITER $$

DROP PROCEDURE IF EXISTS check_cross_species_transmission;
CREATE PROCEDURE check_cross_species_transmission(IN p_pet_id INT, IN p_diagnosis_id INT)
BEGIN

    DECLARE is_transmissible BOOLEAN;
    DECLARE v_owner_id INT;

    -- Check if disease is transmissible
    SELECT is_cross_transmissible INTO is_transmissible
    FROM Diagnosis
    WHERE diagnosis_id = p_diagnosis_id
    LIMIT 1;

    IF is_transmissible THEN
        -- Get the owner
        SELECT owner_id INTO v_owner_id
        FROM Pet
        WHERE pet_id = p_pet_id
        LIMIT 1;

    -- List other pets in the same household (same owner)
    SELECT p.pet_id, p.name AS pet_name, b.breed_name, s.common_name AS species, 'AT RISK - Same household exposure' AS alert_message
    FROM Pet p
        JOIN Breed b ON b.breed_id = p.breed_id
        JOIN Species s ON s.species_id = b.species_id
    WHERE p.owner_id = v_owner_id AND p.pet_id <> p_pet_id AND p.deceased_date IS NULL;
    END IF;
END $$

DELIMITER ;

DELIMITER $$

DROP TRIGGER IF EXISTS alert_cross_species_risk;
CREATE TRIGGER alert_cross_species_risk
AFTER INSERT ON Diagnosis
FOR EACH ROW
BEGIN

    DECLARE v_pet_id INT;

    SELECT mr.pet_id INTO v_pet_id
    FROM Medical_Record mr
    WHERE mr.record_id = NEW.record_id
    LIMIT 1;

    CALL check_cross_species_transmission(v_pet_id, NEW.diagnosis_id);
END $$

DELIMITER ;