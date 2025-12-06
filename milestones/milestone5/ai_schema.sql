/* ================================
   CORE LOOKUP TABLES
================================ */

CREATE TABLE species (
    species_id      INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE breed (
    breed_id        INT IDENTITY(1,1) PRIMARY KEY,
    species_id      INT NOT NULL,
    name            VARCHAR(100) NOT NULL,
    CONSTRAINT fk_breed_species
        FOREIGN KEY (species_id) REFERENCES species(species_id),
    CONSTRAINT uq_breed_species_name
        UNIQUE (species_id, name)
);

CREATE TABLE pet_category (
    pet_category_id INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    description     VARCHAR(1000)
);

CREATE TABLE geographic_region (
    region_id       INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    country         VARCHAR(100),
    state_province  VARCHAR(100),
    city            VARCHAR(100),
    postal_code     VARCHAR(20)
);

CREATE TABLE disease (
    disease_id      INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(150) NOT NULL UNIQUE,
    icd_code        VARCHAR(50),
    zoonotic        BIT NOT NULL DEFAULT 0,
    description     VARCHAR(2000)
);


/* ================================
   CLINICS, CLIENTS, USERS, VETS
================================ */

CREATE TABLE clinic (
    clinic_id       INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    address_line1   VARCHAR(200),
    address_line2   VARCHAR(200),
    city            VARCHAR(100),
    state_province  VARCHAR(100),
    country         VARCHAR(100),
    postal_code     VARCHAR(20),
    phone           VARCHAR(30),
    region_id       INT NULL,
    CONSTRAINT fk_clinic_region
        FOREIGN KEY (region_id) REFERENCES geographic_region(region_id)
);

CREATE TABLE client (
    client_id       INT IDENTITY(1,1) PRIMARY KEY,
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
    is_active       BIT NOT NULL DEFAULT 1,
    created_at      DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE emergency_contact (
    emergency_contact_id INT IDENTITY(1,1) PRIMARY KEY,
    client_id            INT NOT NULL,
    name                 VARCHAR(150) NOT NULL,
    relationship         VARCHAR(100),
    phone                VARCHAR(30),
    email                VARCHAR(150),
    priority             INT NOT NULL DEFAULT 1,  -- lower = higher priority
    is_primary           BIT NOT NULL DEFAULT 0,
    CONSTRAINT fk_emergency_contact_client
        FOREIGN KEY (client_id) REFERENCES client(client_id)
);

CREATE TABLE user_account (
    user_id         INT IDENTITY(1,1) PRIMARY KEY,
    username        VARCHAR(80) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    email           VARCHAR(150),
    full_name       VARCHAR(150),
    is_active       BIT NOT NULL DEFAULT 1,
    last_login_at   DATETIME NULL,
    created_at      DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE role (
    role_id         INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    description     VARCHAR(1000)
);

CREATE TABLE user_role (
    user_id         INT NOT NULL,
    role_id         INT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_user_role_user
        FOREIGN KEY (user_id) REFERENCES user_account(user_id),
    CONSTRAINT fk_user_role_role
        FOREIGN KEY (role_id) REFERENCES role(role_id)
);

CREATE TABLE veterinarian (
    veterinarian_id INT IDENTITY(1,1) PRIMARY KEY,
    user_id         INT NOT NULL UNIQUE,
    license_number  VARCHAR(100) NOT NULL,
    licensing_body  VARCHAR(150),
    license_state   VARCHAR(100),
    license_expires_on DATE NOT NULL,
    is_license_active BIT NOT NULL DEFAULT 1,
    CONSTRAINT fk_veterinarian_user
        FOREIGN KEY (user_id) REFERENCES user_account(user_id)
);

CREATE TABLE vet_license_verification (
    verification_id     INT IDENTITY(1,1) PRIMARY KEY,
    veterinarian_id     INT NOT NULL,
    verification_date   DATETIME NOT NULL DEFAULT GETDATE(),
    status              VARCHAR(50) NOT NULL, -- 'VALID','EXPIRED','SUSPENDED',...
    verified_by_user_id INT NULL,
    notes               VARCHAR(2000),
    CONSTRAINT fk_vet_verif_vet
        FOREIGN KEY (veterinarian_id) REFERENCES veterinarian(veterinarian_id),
    CONSTRAINT fk_vet_verif_user
        FOREIGN KEY (verified_by_user_id) REFERENCES user_account(user_id)
);


/* ================================
   PETS (AGE, DECEASED HANDLING, CATEGORY)
================================ */

CREATE TABLE pet (
    pet_id          INT IDENTITY(1,1) PRIMARY KEY,
    client_id       INT NOT NULL,
    clinic_id       INT NULL,
    name            VARCHAR(150) NOT NULL,
    species_id      INT NOT NULL,
    breed_id        INT NULL,
    date_of_birth   DATE NULL,
    sex             VARCHAR(10),
    pet_category_id INT NULL,
    is_deceased     BIT NOT NULL DEFAULT 0,
    deceased_date   DATE NULL,
    cause_of_death  VARCHAR(255),
    created_at      DATETIME NOT NULL DEFAULT GETDATE(),
    first_visit_at  DATETIME NULL,
    last_visit_at   DATETIME NULL,
    CONSTRAINT fk_pet_client
        FOREIGN KEY (client_id) REFERENCES client(client_id),
    CONSTRAINT fk_pet_clinic
        FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id),
    CONSTRAINT fk_pet_species
        FOREIGN KEY (species_id) REFERENCES species(species_id),
    CONSTRAINT fk_pet_breed
        FOREIGN KEY (breed_id) REFERENCES breed(breed_id),
    CONSTRAINT fk_pet_category
        FOREIGN KEY (pet_category_id) REFERENCES pet_category(pet_category_id)
);


/* ================================
   APPOINTMENTS & VISITS
================================ */

CREATE TABLE appointment (
    appointment_id  INT IDENTITY(1,1) PRIMARY KEY,
    pet_id          INT NOT NULL,
    client_id       INT NOT NULL,
    clinic_id       INT NOT NULL,
    veterinarian_id INT NULL,
    scheduled_start DATETIME NOT NULL,
    scheduled_end   DATETIME NOT NULL,
    reason          VARCHAR(255),
    status          VARCHAR(30) NOT NULL DEFAULT 'SCHEDULED',
    -- 'SCHEDULED','CHECKED_IN','COMPLETED','CANCELLED','NO_SHOW','AUTO_CANCELLED'
    cancellation_reason VARCHAR(255),
    cancelled_at    DATETIME NULL,
    created_at      DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_appointment_pet
        FOREIGN KEY (pet_id) REFERENCES pet(pet_id),
    CONSTRAINT fk_appointment_client
        FOREIGN KEY (client_id) REFERENCES client(client_id),
    CONSTRAINT fk_appointment_clinic
        FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id),
    CONSTRAINT fk_appointment_vet
        FOREIGN KEY (veterinarian_id) REFERENCES veterinarian(veterinarian_id)
);

CREATE TABLE visit (
    visit_id        INT IDENTITY(1,1) PRIMARY KEY,
    appointment_id  INT NULL UNIQUE,
    pet_id          INT NOT NULL,
    clinic_id       INT NOT NULL,
    veterinarian_id INT NULL,
    check_in_time   DATETIME NOT NULL,
    check_out_time  DATETIME NULL,
    notes           VARCHAR(MAX),
    CONSTRAINT fk_visit_appointment
        FOREIGN KEY (appointment_id) REFERENCES appointment(appointment_id),
    CONSTRAINT fk_visit_pet
        FOREIGN KEY (pet_id) REFERENCES pet(pet_id),
    CONSTRAINT fk_visit_clinic
        FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id),
    CONSTRAINT fk_visit_vet
        FOREIGN KEY (veterinarian_id) REFERENCES veterinarian(veterinarian_id)
);


/* ================================
   SYMPTOMS, DIAGNOSES, TREATMENTS
================================ */

CREATE TABLE symptom (
    symptom_id      INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(150) NOT NULL UNIQUE,
    description     VARCHAR(2000)
);

CREATE TABLE diagnosis (
    diagnosis_id    INT IDENTITY(1,1) PRIMARY KEY,
    visit_id        INT NOT NULL,
    disease_id      INT NULL,
    description     VARCHAR(2000),
    is_primary      BIT NOT NULL DEFAULT 0,
    diagnosed_at    DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_diagnosis_visit
        FOREIGN KEY (visit_id) REFERENCES visit(visit_id),
    CONSTRAINT fk_diagnosis_disease
        FOREIGN KEY (disease_id) REFERENCES disease(disease_id)
);

CREATE TABLE diagnosis_symptom (
    diagnosis_id    INT NOT NULL,
    symptom_id      INT NOT NULL,
    PRIMARY KEY (diagnosis_id, symptom_id),
    CONSTRAINT fk_diag_symp_diag
        FOREIGN KEY (diagnosis_id) REFERENCES diagnosis(diagnosis_id),
    CONSTRAINT fk_diag_symp_symp
        FOREIGN KEY (symptom_id) REFERENCES symptom(symptom_id)
);

CREATE TABLE treatment_protocol (
    protocol_id     INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(200) NOT NULL,
    species_id      INT NULL,
    disease_id      INT NULL,
    description     VARCHAR(MAX),
    version         VARCHAR(50),
    is_active       BIT NOT NULL DEFAULT 1,
    CONSTRAINT fk_protocol_species
        FOREIGN KEY (species_id) REFERENCES species(species_id),
    CONSTRAINT fk_protocol_disease
        FOREIGN KEY (disease_id) REFERENCES disease(disease_id)
);

CREATE TABLE treatment_protocol_step (
    protocol_step_id    INT IDENTITY(1,1) PRIMARY KEY,
    protocol_id         INT NOT NULL,
    step_order          INT NOT NULL,
    instructions        VARCHAR(MAX) NOT NULL,
    CONSTRAINT fk_protocol_step_protocol
        FOREIGN KEY (protocol_id) REFERENCES treatment_protocol(protocol_id)
);

CREATE TABLE treatment (
    treatment_id    INT IDENTITY(1,1) PRIMARY KEY,
    visit_id        INT NOT NULL,
    protocol_id     INT NULL,
    veterinarian_id INT NULL,
    treatment_date  DATETIME NOT NULL DEFAULT GETDATE(),
    description     VARCHAR(MAX),
    notes           VARCHAR(MAX),
    CONSTRAINT fk_treatment_visit
        FOREIGN KEY (visit_id) REFERENCES visit(visit_id),
    CONSTRAINT fk_treatment_protocol
        FOREIGN KEY (protocol_id) REFERENCES treatment_protocol(protocol_id),
    CONSTRAINT fk_treatment_vet
        FOREIGN KEY (veterinarian_id) REFERENCES veterinarian(veterinarian_id)
);

CREATE TABLE treatment_outcome (
    outcome_id      INT IDENTITY(1,1) PRIMARY KEY,
    treatment_id    INT NOT NULL UNIQUE,
    outcome_status  VARCHAR(50) NOT NULL, -- 'SUCCESS','PARTIAL','FAILURE','UNKNOWN'
    outcome_notes   VARCHAR(MAX),
    follow_up_needed BIT NOT NULL DEFAULT 0,
    recorded_at     DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_outcome_treatment
        FOREIGN KEY (treatment_id) REFERENCES treatment(treatment_id)
);


/* ================================
   MEDICATIONS & INVENTORY
================================ */

CREATE TABLE medication (
    medication_id   INT IDENTITY(1,1) PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    generic_name    VARCHAR(150),
    form            VARCHAR(50),
    strength        VARCHAR(50),
    unit            VARCHAR(20),
    is_controlled   BIT NOT NULL DEFAULT 0,
    CONSTRAINT uq_medication_unique
        UNIQUE (name, strength, form)
);

CREATE TABLE clinic_medication_inventory (
    inventory_id    INT IDENTITY(1,1) PRIMARY KEY,
    clinic_id       INT NOT NULL,
    medication_id   INT NOT NULL,
    quantity_on_hand DECIMAL(12,3) NOT NULL DEFAULT 0,
    reorder_level   DECIMAL(12,3) NOT NULL DEFAULT 0,
    CONSTRAINT fk_inventory_clinic
        FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id),
    CONSTRAINT fk_inventory_medication
        FOREIGN KEY (medication_id) REFERENCES medication(medication_id),
    CONSTRAINT uq_inventory_clinic_med
        UNIQUE (clinic_id, medication_id)
);

CREATE TABLE medication_inventory_txn (
    txn_id          INT IDENTITY(1,1) PRIMARY KEY,
    inventory_id    INT NOT NULL,
    txn_timestamp   DATETIME NOT NULL DEFAULT GETDATE(),
    txn_type        VARCHAR(30) NOT NULL, -- 'RECEIPT','ADJUSTMENT','DISPENSE','RETURN','CORRECTION'
    quantity_change DECIMAL(12,3) NOT NULL, -- positive/negative
    reference       VARCHAR(100),
    notes           VARCHAR(MAX),
    CONSTRAINT fk_med_txn_inventory
        FOREIGN KEY (inventory_id) REFERENCES clinic_medication_inventory(inventory_id)
);

CREATE TABLE prescription (
    prescription_id INT IDENTITY(1,1) PRIMARY KEY,
    visit_id        INT NOT NULL,
    veterinarian_id INT NOT NULL,
    clinic_id       INT NOT NULL,
    prescribed_at   DATETIME NOT NULL DEFAULT GETDATE(),
    instructions    VARCHAR(MAX),
    CONSTRAINT fk_prescription_visit
        FOREIGN KEY (visit_id) REFERENCES visit(visit_id),
    CONSTRAINT fk_prescription_vet
        FOREIGN KEY (veterinarian_id) REFERENCES veterinarian(veterinarian_id),
    CONSTRAINT fk_prescription_clinic
        FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id)
);

CREATE TABLE prescription_item (
    prescription_item_id   INT IDENTITY(1,1) PRIMARY KEY,
    prescription_id        INT NOT NULL,
    medication_id          INT NOT NULL,
    dosage                 VARCHAR(100),
    frequency              VARCHAR(100),
    duration_days          INT,
    quantity_prescribed    DECIMAL(12,3),
    CONSTRAINT fk_presc_item_presc
        FOREIGN KEY (prescription_id) REFERENCES prescription(prescription_id),
    CONSTRAINT fk_presc_item_med
        FOREIGN KEY (medication_id) REFERENCES medication(medication_id)
);


/* ================================
   DISEASE CASES & CROSS-SPECIES ALERTS
================================ */

CREATE TABLE disease_case (
    case_id         INT IDENTITY(1,1) PRIMARY KEY,
    pet_id          INT NOT NULL,
    disease_id      INT NOT NULL,
    visit_id        INT NULL,
    clinic_id       INT NOT NULL,
    region_id       INT NULL,
    onset_date      DATE NULL,
    confirmed_date  DATE NULL,
    status          VARCHAR(50) NOT NULL DEFAULT 'CONFIRMED', -- 'SUSPECTED','CONFIRMED','RULED_OUT'
    notes           VARCHAR(MAX),
    CONSTRAINT fk_case_pet
        FOREIGN KEY (pet_id) REFERENCES pet(pet_id),
    CONSTRAINT fk_case_disease
        FOREIGN KEY (disease_id) REFERENCES disease(disease_id),
    CONSTRAINT fk_case_visit
        FOREIGN KEY (visit_id) REFERENCES visit(visit_id),
    CONSTRAINT fk_case_clinic
        FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id),
    CONSTRAINT fk_case_region
        FOREIGN KEY (region_id) REFERENCES geographic_region(region_id)
);

CREATE TABLE cross_species_alert (
    alert_id            INT IDENTITY(1,1) PRIMARY KEY,
    disease_id          INT NOT NULL,
    source_species_id   INT NOT NULL,
    target_species_id   INT NOT NULL,
    region_id           INT NULL,
    detected_at         DATETIME NOT NULL DEFAULT GETDATE(),
    description         VARCHAR(MAX),
    is_resolved         BIT NOT NULL DEFAULT 0,
    CONSTRAINT fk_alert_disease
        FOREIGN KEY (disease_id) REFERENCES disease(disease_id),
    CONSTRAINT fk_alert_source_species
        FOREIGN KEY (source_species_id) REFERENCES species(species_id),
    CONSTRAINT fk_alert_target_species
        FOREIGN KEY (target_species_id) REFERENCES species(species_id),
    CONSTRAINT fk_alert_region
        FOREIGN KEY (region_id) REFERENCES geographic_region(region_id)
);


/* ================================
   RESEARCH ACCESS CONTROL
================================ */

CREATE TABLE research_project (
    project_id          INT IDENTITY(1,1) PRIMARY KEY,
    name                VARCHAR(200) NOT NULL,
    description         VARCHAR(MAX),
    created_by_user_id  INT NOT NULL,
    created_at          DATETIME NOT NULL DEFAULT GETDATE(),
    is_active           BIT NOT NULL DEFAULT 1,
    CONSTRAINT fk_project_creator
        FOREIGN KEY (created_by_user_id) REFERENCES user_account(user_id)
);

CREATE TABLE research_access (
    project_id      INT NOT NULL,
    user_id         INT NOT NULL,
    access_level    VARCHAR(50) NOT NULL, -- 'VIEW_DEIDENTIFIED','VIEW_AGGREGATE','ADMIN'
    PRIMARY KEY (project_id, user_id),
    CONSTRAINT fk_res_access_project
        FOREIGN KEY (project_id) REFERENCES research_project(project_id),
    CONSTRAINT fk_res_access_user
        FOREIGN KEY (user_id) REFERENCES user_account(user_id)
);


/* ================================
   EXTERNAL SYSTEM INTEGRATION
================================ */

CREATE TABLE external_system (
    external_system_id INT IDENTITY(1,1) PRIMARY KEY,
    name               VARCHAR(150) NOT NULL UNIQUE,
    description        VARCHAR(MAX)
);

CREATE TABLE external_system_mapping (
    mapping_id         INT IDENTITY(1,1) PRIMARY KEY,
    external_system_id INT NOT NULL,
    local_entity_type  VARCHAR(50) NOT NULL, -- 'PET','CLIENT','VISIT','TREATMENT'
    local_entity_id    INT NOT NULL,
    external_id        VARCHAR(150) NOT NULL,
    CONSTRAINT fk_ext_map_system
        FOREIGN KEY (external_system_id) REFERENCES external_system(external_system_id),
    CONSTRAINT uq_ext_map_local
        UNIQUE (external_system_id, local_entity_type, local_entity_id),
    CONSTRAINT uq_ext_map_external
        UNIQUE (external_system_id, local_entity_type, external_id)
);
