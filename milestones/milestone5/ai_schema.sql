-- AI Generated Schema (MySQL Compatible Syntax, AI Design Structure)
DROP DATABASE IF EXISTS veterinary_clinic_ai;
CREATE DATABASE veterinary_clinic_ai;
USE veterinary_clinic_ai;

-- The AI used 'species' (Same as you)
CREATE TABLE species (
                         species_id      INT AUTO_INCREMENT PRIMARY KEY,
                         name            VARCHAR(100) NOT NULL UNIQUE
);

-- The AI used 'breed' (Same as you)
CREATE TABLE breed (
                       breed_id        INT AUTO_INCREMENT PRIMARY KEY,
                       species_id      INT NOT NULL,
                       name            VARCHAR(100) NOT NULL,
                       CONSTRAINT fk_breed_species FOREIGN KEY (species_id) REFERENCES species(species_id),
                       UNIQUE (species_id, name)
);

-- The AI added 'pet_category' (You didn't have this)
CREATE TABLE pet_category (
                              pet_category_id INT AUTO_INCREMENT PRIMARY KEY,
                              name            VARCHAR(50) NOT NULL UNIQUE,
                              description     TEXT
);

-- The AI added 'geographic_region' (You didn't have this)
CREATE TABLE geographic_region (
                                   region_id       INT AUTO_INCREMENT PRIMARY KEY,
                                   name            VARCHAR(150) NOT NULL,
                                   country         VARCHAR(100),
                                   state_province  VARCHAR(100),
                                   city            VARCHAR(100),
                                   postal_code     VARCHAR(20)
);

-- The AI added 'clinic' (You implied this with Address, but AI made it a table)
CREATE TABLE clinic (
                        clinic_id       INT AUTO_INCREMENT PRIMARY KEY,
                        name            VARCHAR(150) NOT NULL,
                        address_line1   VARCHAR(200),
                        address_line2   VARCHAR(200),
                        city            VARCHAR(100),
                        state_province  VARCHAR(100),
                        country         VARCHAR(100),
                        postal_code     VARCHAR(20),
                        phone           VARCHAR(30),
                        region_id       INT NULL,
                        CONSTRAINT fk_clinic_region FOREIGN KEY (region_id) REFERENCES geographic_region(region_id)
);

-- The AI used 'client' (You used 'Pet_Owner' and 'Registered_User')
CREATE TABLE client (
                        client_id       INT AUTO_INCREMENT PRIMARY KEY,
                        first_name      VARCHAR(100) NOT NULL,
                        last_name       VARCHAR(100) NOT NULL,
                        email           VARCHAR(150),
                        phone           VARCHAR(30),
                        address_line1   VARCHAR(200),
                        address_line2   VARCHAR(200),
                        city            VARCHAR(100),
                        state_province  VARCHAR(100),
                        country         VARCHAR(100),
                        postal_code     VARCHAR(20),
                        is_active       BOOLEAN NOT NULL DEFAULT 1,
                        created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- The AI used 'user_account' (You used 'User')
CREATE TABLE user_account (
                              user_id         INT AUTO_INCREMENT PRIMARY KEY,
                              username        VARCHAR(80) NOT NULL UNIQUE,
                              password_hash   VARCHAR(255) NOT NULL,
                              email           VARCHAR(150),
                              full_name       VARCHAR(150),
                              is_active       BOOLEAN NOT NULL DEFAULT 1,
                              last_login_at   DATETIME NULL,
                              created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE veterinarian (
                              veterinarian_id INT AUTO_INCREMENT PRIMARY KEY,
                              user_id         INT NOT NULL UNIQUE,
                              license_number  VARCHAR(100) NOT NULL,
                              licensing_body  VARCHAR(150),
                              license_state   VARCHAR(100),
                              license_expires_on DATE NOT NULL,
                              is_license_active BOOLEAN NOT NULL DEFAULT 1,
                              CONSTRAINT fk_veterinarian_user FOREIGN KEY (user_id) REFERENCES user_account(user_id)
);

-- The AI used 'pet' (Same as you, but different columns)
CREATE TABLE pet (
                     pet_id          INT AUTO_INCREMENT PRIMARY KEY,
                     client_id       INT NOT NULL, -- You used 'owner_id'
                     clinic_id       INT NULL,
                     name            VARCHAR(150) NOT NULL,
                     species_id      INT NOT NULL,
                     breed_id        INT NULL,
                     date_of_birth   DATE NULL,
                     sex             VARCHAR(10),
                     pet_category_id INT NULL,
                     is_deceased     BOOLEAN NOT NULL DEFAULT 0,
                     deceased_date   DATE NULL,
                     cause_of_death  VARCHAR(255),
                     created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                     first_visit_at  DATETIME NULL,
                     last_visit_at   DATETIME NULL,
                     CONSTRAINT fk_pet_client FOREIGN KEY (client_id) REFERENCES client(client_id),
                     CONSTRAINT fk_pet_clinic FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id),
                     CONSTRAINT fk_pet_species FOREIGN KEY (species_id) REFERENCES species(species_id),
                     CONSTRAINT fk_pet_breed FOREIGN KEY (breed_id) REFERENCES breed(breed_id),
                     CONSTRAINT fk_pet_category FOREIGN KEY (pet_category_id) REFERENCES pet_category(pet_category_id)
);

-- The AI used 'appointment' (Same as you)
CREATE TABLE appointment (
                             appointment_id  INT AUTO_INCREMENT PRIMARY KEY,
                             pet_id          INT NOT NULL,
                             client_id       INT NOT NULL,
                             clinic_id       INT NOT NULL,
                             veterinarian_id INT NULL,
                             scheduled_start DATETIME NOT NULL,
                             scheduled_end   DATETIME NOT NULL,
                             reason          VARCHAR(255),
                             status          VARCHAR(30) NOT NULL DEFAULT 'SCHEDULED',
                             cancellation_reason VARCHAR(255),
                             cancelled_at    DATETIME NULL,
                             created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                             CONSTRAINT fk_appointment_pet FOREIGN KEY (pet_id) REFERENCES pet(pet_id),
                             CONSTRAINT fk_appointment_client FOREIGN KEY (client_id) REFERENCES client(client_id),
                             CONSTRAINT fk_appointment_clinic FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id),
                             CONSTRAINT fk_appointment_vet FOREIGN KEY (veterinarian_id) REFERENCES veterinarian(veterinarian_id)
);

-- The AI used 'visit' and 'diagnosis' (You used 'Medical_Record')
CREATE TABLE visit (
                       visit_id        INT AUTO_INCREMENT PRIMARY KEY,
                       appointment_id  INT NULL UNIQUE,
                       pet_id          INT NOT NULL,
                       clinic_id       INT NOT NULL,
                       veterinarian_id INT NULL,
                       check_in_time   DATETIME NOT NULL,
                       check_out_time  DATETIME NULL,
                       notes           TEXT,
                       CONSTRAINT fk_visit_appointment FOREIGN KEY (appointment_id) REFERENCES appointment(appointment_id),
                       CONSTRAINT fk_visit_pet FOREIGN KEY (pet_id) REFERENCES pet(pet_id),
                       CONSTRAINT fk_visit_clinic FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id),
                       CONSTRAINT fk_visit_vet FOREIGN KEY (veterinarian_id) REFERENCES veterinarian(veterinarian_id)
);