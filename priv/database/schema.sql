-- ============================================
-- 1. CREAR BASE DE DATOS 
-- ============================================
CREATE DATABASE enfermedades_db OWNER estudiante ENCODING 'UTF8';
use enfermedades_db;

-- ============================================
-- 2. ELIMINAR TABLAS PREVIAMENTE CREADAS
-- ============================================
DROP TABLE IF EXISTS enfermedades CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS roles CASCADE;

-- ============================================
-- 3. TABLA DE ROLES
-- ============================================
CREATE TABLE roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- ============================================
-- 4. TABLA DE USUARIOS
-- ============================================
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
    role_id INT NOT NULL DEFAULT 2,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_user_role
        FOREIGN KEY (role_id)
        REFERENCES roles(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ============================================
-- 5. TABLA DE ENFERMEDADES
-- ============================================
CREATE TABLE enfermedades (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    nombre_cientifico VARCHAR(100) NOT NULL,
    nivel_gravedad VARCHAR(20) NOT NULL CHECK (nivel_gravedad IN ('Leve', 'Moderada', 'Grave', 'Critica')),
    sintomas VARCHAR(500) NOT NULL,
    medicamentos VARCHAR(200) NOT NULL,
    es_contagiosa BOOLEAN NOT NULL DEFAULT FALSE,
    es_cubierta_por_pos BOOLEAN NOT NULL DEFAULT FALSE,
    requiere_incapacidad BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 6. INSERTAR ROLES DATA
-- ============================================
INSERT INTO roles (name)
VALUES 
    ('Admin'),
    ('User'),
    ('Estudiante');

-- ============================================
-- 7. INSERTAR USUARIO DATA
-- ============================================
INSERT INTO users (name, email, password, role_id)
VALUES (
    'Administrador',
    'admin@crud.com',
    '$2b$12$eImiTXuWVxfM37uY4JANjQ==', -- Reemplazar por hash real generado con Bcrypt.hash_pwd_salt/1
    1
);

-- ============================================
-- 8. INSERTAR ENFERMEDADES DATA
-- ============================================
INSERT INTO enfermedades (
    nombre, 
    nombre_cientifico, 
    nivel_gravedad, 
    sintomas, 
    medicamentos, 
    es_contagiosa, 
    es_cubierta_por_pos, 
    requiere_incapacidad
)
VALUES
    ('Gripe común', 'Influenza', 'Leve', 'Fiebre, tos, congestión nasal, dolor de garganta', 'Paracetamol, Loratadina', TRUE, TRUE, FALSE),
    ('COVID-19', 'SARS-CoV-2', 'Grave', 'Fiebre, tos seca, dificultad respiratoria, anosmia', 'Paracetamol, Oxígeno suplementario', TRUE, TRUE, TRUE),
    ('Varicela', 'Varicella zoster', 'Moderada', 'Erupción cutánea, picazón, fiebre', 'Aciclovir, Antihistamínicos', TRUE, TRUE, TRUE),
    ('Hipertensión arterial', 'Hipertensión esencial', 'Moderada', 'Dolor de cabeza, mareo, zumbido en los oídos', 'Losartán, Enalapril', FALSE, TRUE, FALSE),
    ('Diabetes tipo 2', 'Diabetes mellitus tipo 2', 'Grave', 'Sed excesiva, fatiga, visión borrosa', 'Metformina, Insulina', FALSE, TRUE, TRUE),
    ('Resfriado común', 'Rhinovirus', 'Leve', 'Estornudos, congestión nasal, malestar leve', 'Descongestionante, Vitamina C', TRUE, FALSE, FALSE);