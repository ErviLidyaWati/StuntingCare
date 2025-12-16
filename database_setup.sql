-- StuntingCare Database Setup
-- PostgreSQL 12+

-- Create Database
CREATE DATABASE stunting_care_db;

\c stunting_care_db;

-- Users Table
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Children Table
CREATE TABLE children (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    birth_date DATE NOT NULL,
    birth_weight DECIMAL(5,2),
    birth_height DECIMAL(5,2),
    blood_type VARCHAR(5),
    nik VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Pregnancies Table
CREATE TABLE pregnancies (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    mother_name VARCHAR(255) NOT NULL,
    father_name VARCHAR(255),
    estimated_due_date DATE NOT NULL,
    hpht_date DATE,
    pregnancy_age_weeks INTEGER,
    blood_type VARCHAR(5),
    height DECIMAL(5,2),
    weight_before_pregnancy DECIMAL(5,2),
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Growth Records Table
CREATE TABLE growth_records (
    id SERIAL PRIMARY KEY,
    child_id INTEGER REFERENCES children(id) ON DELETE CASCADE,
    measurement_date DATE NOT NULL,
    age_months INTEGER NOT NULL,
    weight DECIMAL(5,2) NOT NULL,
    height DECIMAL(5,2) NOT NULL,
    head_circumference DECIMAL(5,2),
    arm_circumference DECIMAL(5,2),
    nutritional_status VARCHAR(50),
    stunting_status VARCHAR(50),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Pregnancy Checkups Table
CREATE TABLE pregnancy_checkups (
    id SERIAL PRIMARY KEY,
    pregnancy_id INTEGER REFERENCES pregnancies(id) ON DELETE CASCADE,
    checkup_date DATE NOT NULL,
    gestational_age_weeks INTEGER NOT NULL,
    weight DECIMAL(5,2),
    blood_pressure VARCHAR(20),
    fundal_height DECIMAL(5,2),
    fetal_heartbeat INTEGER,
    hemoglobin DECIMAL(4,2),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Educational Content Table
CREATE TABLE educational_content (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    content_type VARCHAR(50) NOT NULL,
    description TEXT,
    content TEXT,
    thumbnail_url TEXT,
    video_url TEXT,
    author VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Chat Messages Table
CREATE TABLE chat_messages (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    message TEXT NOT NULL,
    is_user_message BOOLEAN NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Schedules Table
CREATE TABLE schedules (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    child_id INTEGER REFERENCES children(id) ON DELETE CASCADE,
    pregnancy_id INTEGER REFERENCES pregnancies(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    schedule_date DATE NOT NULL,
    schedule_time TIME,
    type VARCHAR(50) NOT NULL,
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Indexes for Performance
CREATE INDEX idx_children_user_id ON children(user_id);
CREATE INDEX idx_growth_records_child_id ON growth_records(child_id);
CREATE INDEX idx_pregnancies_user_id ON pregnancies(user_id);
CREATE INDEX idx_chat_messages_user_id ON chat_messages(user_id);
CREATE INDEX idx_schedules_user_id ON schedules(user_id);
CREATE INDEX idx_educational_content_category ON educational_content(category);

-- Insert Sample Educational Content
INSERT INTO educational_content (title, category, content_type, description, content, author) VALUES
('Apa itu Stunting?', 'Stunting', 'article',
 'Memahami stunting dan dampaknya pada tumbuh kembang anak',
 'Stunting adalah kondisi gagal tumbuh pada anak akibat kekurangan gizi kronis, terutama dalam 1000 hari pertama kehidupan (sejak kehamilan hingga usia 2 tahun). Anak dengan stunting memiliki tinggi badan yang lebih pendek dari standar usianya dan dapat mengalami gangguan perkembangan otak yang berdampak pada kemampuan kognitif di masa depan.',
 'Dr. Sarah Pediatri'),

('Nutrisi Penting untuk Anak', 'Nutrisi Anak', 'article',
 'Panduan lengkap nutrisi yang dibutuhkan anak',
 'Nutrisi seimbang sangat penting untuk pertumbuhan optimal anak. Kebutuhan utama meliputi: Protein (untuk pertumbuhan sel), Karbohidrat (sumber energi), Lemak sehat (untuk perkembangan otak), Vitamin dan mineral (untuk sistem imun dan metabolisme), serta Air yang cukup untuk hidrasi.',
 'Ahli Gizi Rina'),

('Tips MPASI 6 Bulan', 'MPASI', 'article',
 'Cara membuat MPASI pertama untuk bayi 6 bulan',
 'MPASI pertama sebaiknya dimulai dengan tekstur yang lembut dan halus. Mulai dengan pure buah atau sayur tunggal seperti pisang, alpukat, atau ubi. Berikan satu jenis makanan selama 3-5 hari untuk mengidentifikasi alergi. Hindari gula, garam, dan madu pada tahun pertama.',
 'Chef Mama'),

('Jadwal Imunisasi Lengkap', 'Imunisasi', 'article',
 'Jadwal imunisasi anak dari lahir hingga 5 tahun',
 'Imunisasi adalah cara terbaik melindungi anak dari berbagai penyakit berbahaya. Jadwal imunisasi dasar meliputi: Hepatitis B (0-12 bulan), Polio (1-4 bulan), BCG (1 bulan), DPT (2-18 bulan), Campak (9-24 bulan), dan berbagai imunisasi tambahan sesuai rekomendasi dokter.',
 'Kemenkes RI'),

('Tanda Bayi Sehat', 'Tumbuh Kembang', 'article',
 'Ciri-ciri bayi yang tumbuh sehat dan normal',
 'Bayi yang sehat dapat dilihat dari berbagai indikator: berat badan naik sesuai kurva pertumbuhan, aktif dan responsif, ASI atau susu formula tercukupi, BAB dan BAK normal, kulit dan mata bersih, serta mencapai milestone perkembangan sesuai usia.',
 'Dr. Andi Pediatri');

-- Grant Permissions (adjust username as needed)
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO postgres;