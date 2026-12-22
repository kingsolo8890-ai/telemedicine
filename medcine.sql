-- ================================
-- Database Creation
-- ================================
CREATE DATABASE IF NOT EXISTS telemedicine_db;
USE telemedicine_db;

-- ================================
-- Patient Table
-- ================================
CREATE TABLE patient (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    gender ENUM('Male','Female','Other'),
    age INT CHECK (age BETWEEN 0 AND 120),
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ================================
-- Doctor Table
-- ================================
CREATE TABLE doctor (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255) NOT NULL,
    status ENUM('Available','Unavailable') DEFAULT 'Available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ================================
-- Appointment Table
-- ================================
CREATE TABLE appointment (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status ENUM('Pending','Confirmed','Completed','Cancelled') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctor(doctor_id) ON DELETE CASCADE
);

CREATE INDEX idx_appointment_date ON appointment(appointment_date);

-- ================================
-- Electronic Medical Records (EMR)
-- ================================
CREATE TABLE emr (
    emr_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    symptoms TEXT,
    diagnosis TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctor(doctor_id) ON DELETE CASCADE
);

-- ================================
-- Chat Table
-- ================================
CREATE TABLE chat (
    chat_id INT AUTO_INCREMENT PRIMARY KEY,
    sender_role ENUM('Patient','Doctor') NOT NULL,
    sender_id INT NOT NULL,
    receiver_role ENUM('Patient','Doctor') NOT NULL,
    receiver_id INT NOT NULL,
    message TEXT NOT NULL,
    sent_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- Prescription Table
-- ================================
CREATE TABLE prescription (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    medicines TEXT NOT NULL,
    dosage TEXT,
    instructions TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctor(doctor_id) ON DELETE CASCADE
);

-- ================================
-- AI Suggestions Table
-- ================================
CREATE TABLE ai_suggestions (
    suggestion_id INT AUTO_INCREMENT PRIMARY KEY,
    symptoms TEXT NOT NULL,
    suggested_diagnosis TEXT NOT NULL,
    confidence_level DECIMAL(5,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- Admin Table (Optional)
-- ================================
CREATE TABLE admin (
    admin_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- Trigger: Auto-complete appointment
-- ================================
DELIMITER $$

CREATE TRIGGER complete_appointment
AFTER INSERT ON emr
FOR EACH ROW
BEGIN
    UPDATE appointment
    SET status = 'Completed'
    WHERE patient_id = NEW.patient_id
      AND doctor_id = NEW.doctor_id
      AND status = 'Confirmed';
END$$

DELIMITER ;
