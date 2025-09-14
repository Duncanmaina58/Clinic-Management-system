# Clinic Management System Database

## Overview

This project implements a **Clinic Booking & Management System** using MySQL. It is designed to manage patients, doctors, specialties, appointments, services, prescriptions, medications, payments, and user roles.

## Features

* **Patients Management**: Stores patient details such as name, contact, and address.
* **Doctors & Specialties**: Doctors can have multiple specialties (many-to-many relationship).
* **Appointments**: Schedule, track, and manage patient appointments with doctors.
* **Services**: Define services offered by the clinic with prices and durations.
* **Medications & Prescriptions**: Maintain medication catalog and prescriptions linked to appointments.
* **Payments**: Record payments for appointments with multiple methods (Cash, Card, MobileMoney, Insurance).
* **Users & Roles**: Simple access control with roles (Admin, Receptionist, etc.).
* **Views**: Example view `upcoming_appointments` for quick reporting.

## Database Schema

* **patients** – patient records
* **doctors** – doctor records
* **specialties** – medical specialties
* **doctor\_specialties** – join table for doctors and specialties
* **rooms** – consultation/examination rooms
* **services** – medical services offered
* **appointments** – scheduled patient appointments
* **appointment\_services** – services linked to appointments (many-to-many)
* **medications** – medicine catalog
* **prescriptions** – prescriptions tied to appointments
* **prescription\_items** – medications prescribed in each prescription
* **payments** – records of appointment payments
* **roles** – user roles
* **users** – system users

## Getting Started

1. **Clone or download** the repository.
2. Import the `.sql` file into your MySQL server:

   ```bash
   mysql -u root -p < clinic_management_system.sql
   ```
3. The database `clinic_management` will be created with tables and sample data.
4. Verify the data:

   ```sql
   USE clinic_management;
   SHOW TABLES;
   SELECT * FROM patients;
   ```

## Example Queries

* List all upcoming appointments:

  ```sql
  SELECT * FROM upcoming_appointments;
  ```

* Get all patients with their doctors:

  ```sql
  SELECT p.first_name, p.last_name, d.first_name AS doctor_name, a.scheduled_at
  FROM appointments a
  JOIN patients p ON a.patient_id = p.patient_id
  JOIN doctors d ON a.doctor_id = d.doctor_id;
  ```

* Show payments with patient details:

  ```sql
  SELECT pay.payment_id, pay.amount, pay.method, p.first_name, p.last_name
  FROM payments pay
  JOIN appointments a ON pay.appointment_id = a.appointment_id
  JOIN patients p ON a.patient_id = p.patient_id;
  ```

## Requirements

* MySQL 8.0+
* UTF8MB4 support enabled

## Author

Duncan Nyaga Maina

---

This README provides setup instructions, schema details, and example queries for the Clinic Management System Database.
