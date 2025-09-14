-- Clinic Booking & Management System SQL
-- Single .sql file with CREATE DATABASE, CREATE TABLE statements, relationship constraints, and sample data inserts

DROP DATABASE IF EXISTS clinic_management;
CREATE DATABASE clinic_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clinic_management;

-- Patients
CREATE TABLE patients (
  patient_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  date_of_birth DATE,
  gender ENUM('Male','Female','Other') DEFAULT 'Other',
  phone VARCHAR(20),
  email VARCHAR(255),
  address TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_patient_email (email)
) ENGINE=InnoDB;

-- Doctors
CREATE TABLE doctors (
  doctor_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(255),
  hire_date DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_doctor_email (email)
) ENGINE=InnoDB;

-- Specialties
CREATE TABLE specialties (
  specialty_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description VARCHAR(255),
  UNIQUE KEY uq_specialty_name (name)
) ENGINE=InnoDB;

-- Many-to-many between doctors and specialties
CREATE TABLE doctor_specialties (
  doctor_id INT NOT NULL,
  specialty_id INT NOT NULL,
  assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (doctor_id, specialty_id),
  CONSTRAINT fk_ds_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
  CONSTRAINT fk_ds_specialty FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Rooms (optional resource for appointments)
CREATE TABLE rooms (
  room_id INT AUTO_INCREMENT PRIMARY KEY,
  room_number VARCHAR(50) NOT NULL,
  floor VARCHAR(50),
  notes TEXT,
  UNIQUE KEY uq_room_number (room_number)
) ENGINE=InnoDB;

-- Services offered by the clinic
CREATE TABLE services (
  service_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) DEFAULT 0.00,
  duration_minutes INT DEFAULT 30,
  UNIQUE KEY uq_service_name (name)
) ENGINE=InnoDB;

-- Appointments
CREATE TABLE appointments (
  appointment_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  room_id INT,
  scheduled_at DATETIME NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 30,
  status ENUM('Scheduled','Completed','Cancelled','No-Show') DEFAULT 'Scheduled',
  reason VARCHAR(255),
  created_by VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE RESTRICT,
  CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE RESTRICT,
  CONSTRAINT fk_appt_room FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE SET NULL,
  INDEX idx_appointment_sched (doctor_id, scheduled_at),
  INDEX idx_appointment_patient (patient_id, scheduled_at)
) ENGINE=InnoDB;

-- Appointment <-> Service many-to-many (an appointment can have multiple services)
CREATE TABLE appointment_services (
  appointment_id INT NOT NULL,
  service_id INT NOT NULL,
  qty INT NOT NULL DEFAULT 1,
  price_at_time DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (appointment_id, service_id),
  CONSTRAINT fk_as_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE,
  CONSTRAINT fk_as_service FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Medications (catalog)
CREATE TABLE medications (
  medication_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  manufacturer VARCHAR(255),
  unit VARCHAR(50),
  UNIQUE KEY uq_medication_name (name)
) ENGINE=InnoDB;

-- Prescriptions issued for an appointment
CREATE TABLE prescriptions (
  prescription_id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  prescribed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  notes TEXT,
  CONSTRAINT fk_presc_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Prescription details (medication lines)
CREATE TABLE prescription_items (
  prescription_item_id INT AUTO_INCREMENT PRIMARY KEY,
  prescription_id INT NOT NULL,
  medication_id INT NOT NULL,
  dosage VARCHAR(100),
  frequency VARCHAR(100),
  duration_days INT,
  instructions TEXT,
  CONSTRAINT fk_pi_prescription FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE,
  CONSTRAINT fk_pi_medication FOREIGN KEY (medication_id) REFERENCES medications(medication_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Payments for appointments
CREATE TABLE payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  method ENUM('Cash','Card','MobileMoney','Insurance') DEFAULT 'Cash',
  paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  transaction_ref VARCHAR(255),
  CONSTRAINT fk_payment_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Users & roles for simple access control (optional)
CREATE TABLE roles (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE,
  description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  role_id INT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_user_role FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Example view: upcoming appointments
CREATE VIEW upcoming_appointments AS
SELECT a.appointment_id, a.scheduled_at, a.duration_minutes, a.status,
  p.patient_id, CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
  r.room_number
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
LEFT JOIN rooms r ON a.room_id = r.room_id
WHERE a.scheduled_at >= NOW();

-- Sample Data Inserts

-- Patients
INSERT INTO patients (first_name, last_name, date_of_birth, gender, phone, email, address) VALUES
('John', 'Doe', '1990-05-15', 'Male', '0712345678', 'john.doe@example.com', 'Nairobi, Kenya'),
('Mary', 'Wambui', '1985-11-02', 'Female', '0723456789', 'mary.wambui@example.com', 'Thika, Kenya');

-- Doctors
INSERT INTO doctors (first_name, last_name, phone, email, hire_date) VALUES
('James', 'Kamau', '0734567890', 'james.kamau@example.com', '2020-01-15'),
('Lucy', 'Njeri', '0745678901', 'lucy.njeri@example.com', '2021-06-01');

-- Specialties
INSERT INTO specialties (name, description) VALUES
('General Practice', 'General medical care'),
('Pediatrics', 'Child healthcare');

-- Doctor Specialties
INSERT INTO doctor_specialties (doctor_id, specialty_id) VALUES
(1, 1),
(2, 2);

-- Rooms
INSERT INTO rooms (room_number, floor, notes) VALUES
('101', '1st Floor', 'Consultation Room'),
('202', '2nd Floor', 'Examination Room');

-- Services
INSERT INTO services (name, description, price, duration_minutes) VALUES
('Consultation', 'General consultation with doctor', 1000.00, 30),
('Child Checkup', 'Routine pediatric checkup', 1500.00, 45);

-- Medications
INSERT INTO medications (name, manufacturer, unit) VALUES
('Paracetamol', 'Medipharm Ltd', '500mg Tablet'),
('Amoxicillin', 'HealthPharma', '250mg Capsule');

-- Roles
INSERT INTO roles (name, description) VALUES
('Admin', 'System administrator'),
('Receptionist', 'Front desk user');

-- Users
INSERT INTO users (username, password_hash, full_name, email, role_id) VALUES
('admin', 'hashed_password_here', 'System Admin', 'admin@clinic.com', 1),
('reception', 'hashed_password_here', 'Front Desk', 'reception@clinic.com', 2);

-- Appointments
INSERT INTO appointments (patient_id, doctor_id, room_id, scheduled_at, duration_minutes, status, reason, created_by) VALUES
(1, 1, 1, '2025-09-20 10:00:00', 30, 'Scheduled', 'General checkup', 'admin'),
(2, 2, 2, '2025-09-21 14:00:00', 45, 'Scheduled', 'Child fever', 'reception');

-- Appointment Services
INSERT INTO appointment_services (appointment_id, service_id, qty, price_at_time) VALUES
(1, 1, 1, 1000.00),
(2, 2, 1, 1500.00);

-- Prescriptions
INSERT INTO prescriptions (appointment_id, notes) VALUES
(1, 'Take as prescribed'),
(2, 'For fever reduction');

-- Prescription Items
INSERT INTO prescription_items (prescription_id, medication_id, dosage, frequency, duration_days, instructions) VALUES
(1, 1, '1 Tablet', 'Every 8 hours', 5, 'Take after meals'),
(2, 2, '1 Capsule', 'Every 12 hours', 7, 'Take with water');

-- Payments
INSERT INTO payments (appointment_id, amount, method, transaction_ref) VALUES
(1, 1000.00, 'Cash', 'TXN1001'),
(2, 1500.00, 'MobileMoney', 'TXN1002');

-- End of SQL file with sample inserts
