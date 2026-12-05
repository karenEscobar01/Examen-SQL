CREATE DATABASE medisistema;

USE medisistema;

CREATE TABLE tipos_medico (
id INT AUTO_INCREMENT PRIMARY KEY, 
nombre VARCHAR(40) NOT NULL);

CREATE TABLE tipos_empleado (
id INT AUTO_INCREMENT PRIMARY KEY, 
nombre VARCHAR(50) NOT NULL);

CREATE TABLE especialidades (
id INT AUTO_INCREMENT PRIMARY KEY, 
nombre VARCHAR(80) NOT NULL);

CREATE TABLE medicos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  telefono VARCHAR(20) NOT NULL,
  direccion VARCHAR(150) NOT NULL,
  fecha_ingreso DATE NOT NULL,
  tipo_medico_id INT NOT NULL, especialidad_id INT NOT NULL,
  FOREIGN KEY (tipo_medico_id) REFERENCES tipos_medico(id),
  FOREIGN KEY (especialidad_id) REFERENCES especialidades(id)
);

CREATE TABLE empleados (
  id INT AUTO_INCREMENT PRIMARY KEY,
  telefono VARCHAR(20) NOT NULL,
  nombre VARCHAR(100) NOT NULL,
  direccion VARCHAR(150) NOT NULL,
  fecha_ingreso DATE NOT NULL,
  tipo_empleado_id INT NOT NULL,
  FOREIGN KEY (tipo_empleado_id) REFERENCES tipos_empleado(id)
);

CREATE TABLE supervision_empleados_medicos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  empleado_id INT NOT NULL, medico_id INT NOT NULL,
  FOREIGN KEY (empleado_id) REFERENCES empleados(id),
  FOREIGN KEY (medico_id) REFERENCES medicos(id)
);

CREATE TABLE horarios_consulta (
  id INT AUTO_INCREMENT PRIMARY KEY, 
  medico_id INT NOT NULL,
  dia_semana VARCHAR(15) NOT NULL,
  horInicial TIME NOT NULL,
  horfinal TIME NOT NULL,
  FOREIGN KEY (medico_id) REFERENCES medicos(id),
  CONSTRAINT chk_horas_consulta CHECK (horfinal > horInicial)
);

CREATE TABLE sustituciones (
  id INT AUTO_INCREMENT PRIMARY KEY, 
  medico_sustituto_id INT NOT NULL,
  medico_reemplazado_id INT NOT NULL,
  fechaInicio DATE NOT NULL, 
  fechaFin DATE NOT NULL,
  FOREIGN KEY (medico_sustituto_id) REFERENCES medicos(id),
  FOREIGN KEY (medico_reemplazado_id) REFERENCES medicos(id)
);

CREATE TABLE vacaciones (
   id INT AUTO_INCREMENT PRIMARY KEY,
   Cargo ENUM('MEDICO','EMPLEADO') NOT NULL,
   fecha_inicio DATE NOT NULL,
   fecha_fin DATE NOT NULL,
   medico_id INT NULL, 
   empleado_id INT NULL,
   planificados INT NOT NULL, 
   disfrutados INT NOT NULL,
   FOREIGN KEY (medico_id) REFERENCES medicos(id),
   FOREIGN KEY (empleado_id) REFERENCES empleados(id),
   CONSTRAINT chk_vacaciones_fechas CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE pacientes (
  id INT AUTO_INCREMENT PRIMARY KEY, 
  nombre VARCHAR(100) NOT NULL,
  telefono VARCHAR(20) NOT NULL, 
  direccion VARCHAR(150) NOT NULL,
  medico_asignado_id INT NOT NULL,
  fecha_ingreso DATE NOT NULL,
  FOREIGN KEY (medico_asignado_id) REFERENCES medicos(id)
);

CREATE TABLE atenciones_medicas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  paciente_id INT NOT NULL, 
  medico_id INT NOT NULL,
  fecha_atencion DATE NOT NULL, 
  estado VARCHAR(20) NOT NULL DEFAULT 'REALIZADA',
  FOREIGN KEY (paciente_id) REFERENCES pacientes(id),
  FOREIGN KEY (medico_id) REFERENCES medicos(id)
);

INSERT INTO tipos_medico (nombre) VALUES ('Titular'), ('Sustituto'), ('Interino');

INSERT INTO tipos_empleado (nombre) VALUES ('Administrativo'), ('ATS'), ('Auxiliar de Enfermería'), ('Celador');

INSERT INTO especialidades (nombre) VALUES ('Medicina General'), ('Pediatría');

INSERT INTO medicos (nombre, telefono, direccion, fecha_ingreso, tipo_medico_id, especialidad_id) VALUES
('Karen Escobar', '3001112233', 'Calle 45 # 12-30, Bucaramanga', '2023-02-01', 1, 1),
('Duban Bernal', '3002223344', 'Carrera 27 # 34-15, Bucaramanga', '2023-05-10', 1, 2),
('Juan Esparza', '3003334455', 'Calle 10 # 8-20, Girón', '2024-01-15', 2, 1),
('Kendy Franco', '3004445566', 'Carrera 15 # 22-10, Floridablanca', '2024-03-01', 2, 2),
('Paola Herrera', '3005556677', 'Calle 56 # 19-40, Bucaramanga', '2022-08-20', 1, 1),
('Andres Garnica', '3006667788', 'Carrera 9 # 14-05, Girón', '2024-06-12', 2, 1),
('Camila Torres', '3007778899', 'Calle 33 # 28-11, Bucaramanga', '2024-09-01', 3, 1);

INSERT INTO empleados (nombre, telefono, direccion, fecha_ingreso, tipo_empleado_id) VALUES
('Deysi Pinto', '3101112233', 'Calle 18 # 11-04, Girón', '2022-03-15', 1),
('Alba Mercedez', '3102223344', 'Carrera 33 # 48-22, Bucaramanga', '2023-01-10', 2),
('Carmen Villalobos', '3103334455', 'Calle 24 # 16-09, Floridablanca', '2021-11-05', 1),
('Alejandra Perez', '3104445566', 'Carrera 12 # 9-50, Girón', '2024-02-18', 2);

INSERT INTO pacientes (nombre, telefono, direccion, medico_asignado_id, fecha_ingreso) VALUES
('Alejandro Escobar', '3151112233', 'Calle 12 # 5-18, Girón', 1, '2024-04-10'),
('Eliam Martínez', '3152223344', 'Carrera 21 # 30-12, Bucaramanga', 1, '2024-05-22'),
('Sofía Alvarez', '3153334455', 'Calle 40 # 14-25, Floridablanca', 2, '2024-07-03'),
('Mateo Rojas', '3154445566', 'Carrera 7 # 11-30, Girón', 1, '2024-08-14'),
('Valeria Gómez', '3155556677', 'Calle 52 # 23-08, Bucaramanga', 1, '2024-09-19'),
('Lucas Pérez', '3156667788', 'Carrera 19 # 41-17, Bucaramanga', 1, '2024-10-02'),
('Isabella Díaz', '3157778899', 'Calle 9 # 6-45, Girón', 1, '2024-11-11'),
('Samuel Castro', '3158889900', 'Carrera 29 # 18-33, Floridablanca', 2, '2025-01-20');

INSERT INTO supervision_empleados_medicos (empleado_id, medico_id) VALUES
(1, 1),
(2, 2);

INSERT INTO horarios_consulta (medico_id, dia_semana, horInicial, horfinal) VALUES
(1, 'Lunes', '08:00:00', '12:00:00'),
(1, 'Miércoles', '08:00:00', '12:00:00'),
(2, 'Martes', '09:00:00', '13:00:00'),
(3, 'Jueves', '14:00:00', '17:00:00'),
(4, 'Miércoles', '07:00:00', '10:00:00'),
(5, 'Viernes', '08:00:00', '13:00:00'),
(6, 'Miércoles', '09:00:00', '09:30:00');

INSERT INTO sustituciones (medico_sustituto_id, medico_reemplazado_id, fechaInicio, fechaFin) VALUES
(3, 1, DATE_SUB(CURDATE(), INTERVAL 1 DAY), DATE_ADD(CURDATE(), INTERVAL 5 DAY));

INSERT INTO vacaciones (Cargo, fecha_inicio, fecha_fin, medico_id, empleado_id, planificados, disfrutados) VALUES
('MEDICO', '2026-01-10', '2026-01-19', 1, NULL, 22, 10),
('EMPLEADO', '2026-02-01', '2026-02-12', NULL, 1, 24, 12),
('EMPLEADO', '2026-03-05', '2026-03-10', NULL, 2, 15, 6),
('EMPLEADO', '2026-04-01', '2026-04-14', NULL, 3, 25, 14),
('MEDICO', '2026-05-10', '2026-05-21', 2, NULL, 24, 12);

INSERT INTO atenciones_medicas (paciente_id, medico_id, fecha_atencion, estado) VALUES
(1, 1, CURDATE(), 'REALIZADA'),
(2, 1, CURDATE(), 'REALIZADA'),
(3, 2, CURDATE(), 'REALIZADA'),
(4, 1, CURDATE(), 'REALIZADA'),
(5, 1, CURDATE(), 'REALIZADA'),
(6, 1, CURDATE(), 'REALIZADA'),
(7, 1, CURDATE(), 'REALIZADA');
