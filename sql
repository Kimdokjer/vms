
CREATE DATABASE visitflow;
USE visitflow;

CREATE TABLE hosts (
  id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  department VARCHAR(100) NOT NULL,
  phone VARCHAR(50),
  is_active BOOLEAN DEFAULT true,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Visitors
CREATE TABLE visitors (
  id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(50) NOT NULL,
  company VARCHAR(255),
  id_type VARCHAR(50),
  id_number VARCHAR(100),
  photo_url VARCHAR(500),
  is_blacklisted BOOLEAN DEFAULT false,
  notes TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Appointments
CREATE TABLE appointments (
  id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
  visitor_id VARCHAR(36),
  host_id VARCHAR(36),
  purpose VARCHAR(255) NOT NULL,
  scheduled_date DATE NOT NULL,
  scheduled_time TIME NOT NULL,
  duration_minutes INT DEFAULT 60,
  status ENUM('pending', 'confirmed', 'cancelled', 'completed', 'no_show') DEFAULT 'pending',
  verification_code VARCHAR(8) UNIQUE,
  qr_code_url VARCHAR(500),
  notes TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (visitor_id) REFERENCES visitors(id) ON DELETE CASCADE,
  FOREIGN KEY (host_id) REFERENCES hosts(id) ON DELETE CASCADE
);

-- Check-ins/Check-outs
CREATE TABLE check_ins (
  id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
  appointment_id VARCHAR(36),
  visitor_id VARCHAR(36),
  check_in_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  check_out_time DATETIME,
  badge_number VARCHAR(20),
  photo_url VARCHAR(500),
  notes TEXT,
  FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE,
  FOREIGN KEY (visitor_id) REFERENCES visitors(id) ON DELETE CASCADE
);

-- Create indexes
CREATE INDEX idx_appointments_date ON appointments(scheduled_date);
CREATE INDEX idx_appointments_status ON appointments(status);
CREATE INDEX idx_appointments_verification_code ON appointments(verification_code);
CREATE INDEX idx_check_ins_appointment ON check_ins(appointment_id);
CREATE INDEX idx_visitors_email ON visitors(email);

-- Insert sample hosts
INSERT INTO hosts (id, name, email, department, phone) VALUES
  (UUID(), 'John Smith', 'john.smith@company.com', 'Engineering', '+1-555-0101'),
  (UUID(), 'Sarah Johnson', 'sarah.johnson@company.com', 'Marketing', '+1-555-0102'),
  (UUID(), 'Michael Chen', 'michael.chen@company.com', 'Sales', '+1-555-0103'),
  (UUID(), 'Emily Davis', 'emily.davis@company.com', 'Human Resources', '+1-555-0104'),
  (UUID(), 'Robert Wilson', 'robert.wilson@company.com', 'Finance', '+1-555-0105');

-- Trigger to auto-generate verification code
DELIMITER //

CREATE TRIGGER before_appointment_insert
BEFORE INSERT ON appointments
FOR EACH ROW
BEGIN
  IF NEW.verification_code IS NULL THEN
    SET NEW.verification_code = UPPER(LEFT(MD5(RAND()), 8));
  END IF;
END//

DELIMITER ;
