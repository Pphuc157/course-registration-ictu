SET client_encoding = 'UTF8';

-- ==========================================
-- PHAN 1: TAO 16 BANG CHUAN 3NF (HE THONG ICTU)
-- ==========================================

-- 1. Bang vai tro he thong
CREATE TABLE roles (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255)
);

-- 2. Bang tai khoan nguoi dung
CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Bang phan quyen nguoi dung (N-N)
CREATE TABLE user_roles (
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id BIGINT NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- 4. Bang Khoa
CREATE TABLE faculties (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL
);

-- 5. Bang Nganh dao tao
CREATE TABLE majors (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    faculty_id BIGINT NOT NULL REFERENCES faculties(id)
);

-- 6. Bang Lop sinh hoat
CREATE TABLE academic_classes (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    class_code VARCHAR(30) NOT NULL UNIQUE,
    major_id BIGINT NOT NULL REFERENCES majors(id),
    cohort_year INT NOT NULL
);

-- 7. Bang Sinh vien
CREATE TABLE students (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    student_code VARCHAR(20) NOT NULL UNIQUE,
    class_id BIGINT NOT NULL REFERENCES academic_classes(id),
    date_of_birth DATE,
    gender VARCHAR(10),
    gpa NUMERIC(4, 2) DEFAULT 0.00
);

-- 8. Bang Giang vien
CREATE TABLE lecturers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    lecturer_code VARCHAR(20) NOT NULL UNIQUE,
    faculty_id BIGINT NOT NULL REFERENCES faculties(id),
    degree VARCHAR(50)
);

-- 9. Bang Hoc phan (Mon hoc)
CREATE TABLE courses (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    credits INT NOT NULL CHECK (credits > 0),
    theory_credits INT NOT NULL DEFAULT 0,
    lab_credits INT NOT NULL DEFAULT 0,
    prerequisite_course_id BIGINT REFERENCES courses(id)
);

-- 10. Bang Hoc ky
CREATE TABLE semesters (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    academic_year VARCHAR(20) NOT NULL,
    term INT NOT NULL CHECK (term IN (1, 2, 3)),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    registration_open BOOLEAN NOT NULL DEFAULT FALSE,
    is_current BOOLEAN NOT NULL DEFAULT FALSE
);

-- 11. Bang Phong hoc
CREATE TABLE rooms (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    room_code VARCHAR(30) NOT NULL UNIQUE,
    building VARCHAR(50) NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    room_type VARCHAR(30) NOT NULL
);

-- 12. Bang Lop hoc phan (Co kiem soat si so & khoa bi quan)
CREATE TABLE course_sections (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    section_code VARCHAR(30) NOT NULL UNIQUE,
    course_id BIGINT NOT NULL REFERENCES courses(id),
    semester_id BIGINT NOT NULL REFERENCES semesters(id),
    lecturer_id BIGINT REFERENCES lecturers(id),
    max_seats INT NOT NULL CHECK (max_seats > 0),
    current_seats INT NOT NULL DEFAULT 0 CHECK (current_seats >= 0 AND current_seats <= max_seats),
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN'
);

-- 13. Bang Lich hoc chi tiet
CREATE TABLE class_schedules (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    section_id BIGINT NOT NULL REFERENCES course_sections(id) ON DELETE CASCADE,
    room_id BIGINT NOT NULL REFERENCES rooms(id),
    day_of_week INT NOT NULL CHECK (day_of_week BETWEEN 2 AND 8),
    start_period INT NOT NULL CHECK (start_period BETWEEN 1 AND 15),
    end_period INT NOT NULL CHECK (end_period >= start_period AND end_period <= 15)
);

-- 14. Bang Dang ky tin chi
CREATE TABLE enrollments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id BIGINT NOT NULL REFERENCES students(id),
    section_id BIGINT NOT NULL REFERENCES course_sections(id),
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'REGISTERED',
    UNIQUE (student_id, section_id)
);

-- 15. Bang Diem hoc phan (Chuan quy che ICTU: 5% CC + 15% LMS + 30% TH + 50% Thi)
CREATE TABLE grades (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id BIGINT NOT NULL UNIQUE REFERENCES enrollments(id) ON DELETE CASCADE,
    attendance_score NUMERIC(4, 2) CHECK (attendance_score BETWEEN 0 AND 10),
    lms_quiz_score NUMERIC(4, 2) CHECK (lms_quiz_score BETWEEN 0 AND 10),
    skill_test_score NUMERIC(4, 2) CHECK (skill_test_score BETWEEN 0 AND 10),
    final_exam_score NUMERIC(4, 2) CHECK (final_exam_score BETWEEN 0 AND 10),
    total_score_10 NUMERIC(4, 2),
    letter_grade VARCHAR(5),
    gpa_point NUMERIC(3, 2),
    is_locked BOOLEAN NOT NULL DEFAULT FALSE
);

-- 16. Bang Hoa don hoc phi
CREATE TABLE tuition_invoices (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id BIGINT NOT NULL REFERENCES students(id),
    semester_id BIGINT NOT NULL REFERENCES semesters(id),
    total_credits INT NOT NULL DEFAULT 0,
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    paid_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'UNPAID',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (student_id, semester_id)
);

-- ==========================================
-- PHAN 2: NAP DU LIEU MAU (SEED DATA)
-- ==========================================

INSERT INTO roles (name, description) VALUES 
('ROLE_STUDENT', 'Sinh viên'), 
('ROLE_LECTURER', 'Giảng viên'), 
('ROLE_ACADEMIC', 'Phòng Đào tạo');

INSERT INTO users (username, password_hash, full_name, email) VALUES 
('DTC235200592', '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG', 'Phạm Công Phúc', 'dtc235200592@ictu.edu.vn'),
('GV001', '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG', 'TS. Nguyễn Văn An', 'annv@ictu.edu.vn');

INSERT INTO user_roles (user_id, role_id) VALUES (1, 1), (2, 2);

INSERT INTO faculties (code, name) VALUES ('CNTT', 'Khoa Công nghệ thông tin');
INSERT INTO majors (code, name, faculty_id) VALUES ('7480201', 'Công nghệ thông tin', 1);
INSERT INTO academic_classes (class_code, major_id, cohort_year) VALUES ('CNTTK22A', 1, 2023);

INSERT INTO students (user_id, student_code, class_id, date_of_birth, gender, gpa) VALUES 
(1, 'DTC235200592', 1, '2005-08-13', 'MALE', 3.45);

INSERT INTO lecturers (user_id, lecturer_code, faculty_id, degree) VALUES 
(2, 'GV001', 1, 'Tiến sĩ');

INSERT INTO courses (code, name, credits, theory_credits, lab_credits) VALUES 
('INT1340', 'Lập trình hướng đối tượng Java', 3, 2, 1),
('INT1341', 'Cơ sở dữ liệu phân tán', 3, 2, 1);

INSERT INTO semesters (academic_year, term, start_date, end_date, registration_open, is_current) VALUES 
('2026-2027', 1, '2026-09-01', '2027-01-15', TRUE, TRUE);

INSERT INTO rooms (room_code, building, capacity, room_type) VALUES 
('C1-302', 'Nhà C1', 65, 'LT'),
('C2-405', 'Nhà C2', 40, 'PM');

INSERT INTO course_sections (section_code, course_id, semester_id, lecturer_id, max_seats, current_seats, status) VALUES 
('INT1340_K22A_01', 1, 1, 1, 60, 58, 'OPEN'),
('INT1341_K22A_01', 2, 1, 1, 50, 30, 'OPEN');

INSERT INTO class_schedules (section_id, room_id, day_of_week, start_period, end_period) VALUES 
(1, 1, 2, 1, 3),
(2, 1, 4, 7, 9);