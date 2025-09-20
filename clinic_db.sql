-- clinic_db.sql
-- Clinic Booking System schema
-- Author: Faith Kamau 
-- Date: 2025-09-20
-- Purpose: Create a relational database with tables, keys, and relationships.

-- 1. Create database and switch to it
CREATE DATABASE IF NOT EXISTS clinic_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clinic_db;

-- 2. Lookup / supporting tables (create parents first)

-- Specialties (for doctors)
CREATE TABLE specialties (
    specialty_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- Rooms (consultation / surgery / therapy)
CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(20) NOT NULL UNIQUE,
    room_type ENUM('Consultation','Surgery','Therapy','Other') NOT NULL DEFAULT 'Consultation',
    capacity INT NOT NULL DEFAULT 1,
    notes TEXT
);

-- Insurance providers
CREATE TABLE insurance_providers (
    provider_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    contact_phone VARCHAR(50),
    contact_email VARCHAR(100)
);

-- 3. Core entities

-- Patients
CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender ENUM('Male','Female','Other') DEFAULT 'Other',
    phone VARCHAR(30) UNIQUE,
    email VARCHAR(150) UNIQUE,
    address TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Doctors
CREATE TABLE doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(30) UNIQUE,
    hire_date DATE,
    notes TEXT
);

-- 4. Many-to-Many: doctors <-> specialties
CREATE TABLE doctor_specialties (
    doctor_id INT NOT NULL,
    specialty_id INT NOT NULL,
    PRIMARY KEY (doctor_id, specialty_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 5. Appointments (links patients, doctors, optional room)
CREATE TABLE appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT,
    room_id INT,
    scheduled_at DATETIME NOT NULL,
    duration_minutes INT DEFAULT 30,
    status ENUM('scheduled','completed','cancelled','no_show') NOT NULL DEFAULT 'scheduled',
    reason VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    -- Foreign keys:
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE SET NULL ON UPDATE CASCADE,
    -- Prevent a double booking in the same room at same datetime (simple uniqueness hint)
    UNIQUE KEY uq_room_time (room_id, scheduled_at)
);

-- 6. Medications
CREATE TABLE medications (
    medication_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    manufacturer VARCHAR(150),
    unit_price DECIMAL(10,2) DEFAULT 0.00,
    notes TEXT
);

-- 7. Prescriptions (one per appointment; can be optional)
CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL,
    prescribed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 8. Prescription items (many-to-many between prescriptions and medications)
CREATE TABLE prescription_items (
    prescription_id INT NOT NULL,
    medication_id INT NOT NULL,
    dosage VARCHAR(100) NOT NULL,        -- e.g., "500mg twice daily"
    quantity INT NOT NULL DEFAULT 1,
    instructions TEXT,
    PRIMARY KEY (prescription_id, medication_id),
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (medication_id) REFERENCES medications(medication_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 9. Invoices (links patient, optional appointment)
CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    appointment_id INT,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    issued_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('unpaid','paid','partial','cancelled') NOT NULL DEFAULT 'unpaid',
    notes TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 10. Payments (can have multiple payments per invoice)
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    method ENUM('cash','card','insurance','online') DEFAULT 'card',
    transaction_ref VARCHAR(150),
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 11. Patient insurance (many-to-one patient -> provider, allow multiple policies)
CREATE TABLE patient_insurances (
    patient_id INT NOT NULL,
    provider_id INT NOT NULL,
    policy_number VARCHAR(100) NOT NULL,
    primary_policy BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (patient_id, provider_id, policy_number),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (provider_id) REFERENCES insurance_providers(provider_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 12. Optional: notes table for patient history (one-to-many)
CREATE TABLE patient_notes (
    note_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    author VARCHAR(150),
    note_text TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Index recommendations (non-critical but helpful)
CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_doctor ON appointments(doctor_id);
CREATE INDEX idx_invoices_patient ON invoices(patient_id);

-- SAMPLE DATA (small set to test the schema)
INSERT INTO specialties (name, description) VALUES
('General Practice', 'Primary care and general consultations'),
('Pediatrics', 'Child health specialist'),
('Cardiology', 'Heart specialist');

INSERT INTO rooms (room_number, room_type, capacity) VALUES
('C101', 'Consultation', 1),
('S201', 'Surgery', 2);

INSERT INTO insurance_providers (name, contact_phone, contact_email) VALUES
('HealthPlus Insurance', '+254700000001', 'info@healthplus.example'),
('CareShield', '+254700000002', 'support@careshield.example');

INSERT INTO patients (first_name, last_name, date_of_birth, gender, phone, email, address)
VALUES
('Faith', 'Kamau', '1998-06-15', 'Female', '+254700111222', 'faith@example.com', 'Nairobi, Kenya'),
('Kelvin', 'Mwaniki', '1995-03-22', 'Male', '+254700333444', 'kelvin@example.com', 'Nairobi, Kenya');

INSERT INTO doctors (first_name, last_name, email, phone, hire_date)
VALUES
('Alice', 'Mwangi', 'alice.mwangi@clinic.example', '+254700555666', '2018-02-01'),
('David', 'Kimani', 'david.kimani@clinic.example', '+254700777888', '2019-05-10');

-- Link doctors to specialties
INSERT INTO doctor_specialties (doctor_id, specialty_id) VALUES
(1, 1), -- Dr Alice -> General Practice
(2, 3); -- Dr David -> Cardiology

-- Create sample appointments
INSERT INTO appointments (patient_id, doctor_id, room_id, scheduled_at, duration_minutes, status, reason)
VALUES
(1, 1, 1, '2025-09-25 09:30:00', 30, 'scheduled', 'General check-up'),
(2, 2, 1, '2025-09-25 10:30:00', 30, 'scheduled', 'Chest pain follow-up');

-- Create a sample invoice for first appointment
INSERT INTO invoices (patient_id, appointment_id, total_amount, status)
VALUES (1, 1, 5000.00, 'unpaid');

-- Record a payment (partial)
INSERT INTO payments (invoice_id, amount, method, transaction_ref)
VALUES (1, 2000.00, 'card', 'TXN-0001');

-- Sample medication and prescription
INSERT INTO medications (name, manufacturer, unit_price) VALUES ('Amoxicillin 500mg', 'PharmaCo', 12.50);
INSERT INTO prescriptions (appointment_id, notes) VALUES (1, 'Prescribed for infection');
INSERT INTO prescription_items (prescription_id, medication_id, dosage, quantity, instructions)
VALUES (1, 1, '500mg 3 times daily', 21, 'Take after meals');

--TEST to see it the tables were created successfully
SHOW TABLES;
USE clinic_db;

SELECT * FROM Patients;
SELECT * FROM Appointments;