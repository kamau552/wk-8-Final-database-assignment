# Clinic Booking System Database

## 📌 Project Overview
This project is a **Clinic Booking System** database built using **MySQL**.  
It models the core entities and relationships of a small clinic, including patients, doctors, appointments, invoices, and prescriptions.  

The goal is to demonstrate knowledge of **relational database design**, including:
- Proper table structures
- Primary and foreign keys
- One-to-One, One-to-Many, and Many-to-Many relationships
- Constraints for data integrity

---

## 🏗️ Database Schema

### Tables:
1. **Patients** – Stores patient details.
2. **Doctors** – Stores doctor details.
3. **Specialties** – Lookup table for medical specialties.
4. **Doctor_Specialties** – Junction table (many-to-many: doctors ↔ specialties).
5. **Rooms** – Stores clinic rooms where appointments are held.
6. **Appointments** – Connects patients, doctors, and rooms.
7. **Invoices** – Billing information linked to appointments.
8. **Payments** – Records payments against invoices (1-to-1).
9. **Medications** – Lookup table for medicines.
10. **Prescriptions** – Links appointments to medications.

---

## 🔑 Relationships

- **One-to-Many**
  - One patient → Many appointments
  - One doctor → Many appointments
  - One room → Many appointments
  - One appointment → Many prescriptions

- **Many-to-Many**
  - Doctors ↔ Specialties (via `Doctor_Specialties`)
  - Appointments ↔ Medications (via `Prescriptions`)

- **One-to-One**
  - Each invoice ↔ One payment

---

## ⚙️ Setup Instructions

1. Open MySQL or any MySQL client (e.g., MySQL Workbench, phpMyAdmin).
2. Run the provided SQL file:

   ```sql
   SOURCE clinic_booking_system.sql;