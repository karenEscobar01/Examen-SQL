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
  tipo_medico_id INT NOT NULL, especialidad_id INT NOT NULL,
  FOREIGN KEY (tipo_medico_id) REFERENCES tipos_medico(id),
  FOREIGN KEY (especialidad_id) REFERENCES especialidades(id)
);

CREATE TABLE empleados (
  id INT AUTO_INCREMENT PRIMARY KEY, 
  nombre VARCHAR(100) NOT NULL,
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
  FOREIGN KEY (medico_id) REFERENCES medicos(id)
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
  medico_id INT NULL, 
  empleado_id INT NULL,
  planificados INT NOT NULL, 
  disfrutados INT NOT NULL,
  FOREIGN KEY (medico_id) REFERENCES medicos(id),
  FOREIGN KEY (empleado_id) REFERENCES empleados(id)
);

CREATE TABLE pacientes (
  id INT AUTO_INCREMENT PRIMARY KEY, 
  nombre VARCHAR(100) NOT NULL,
  medico_asignado_id INT NOT NULL,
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

INSERT INTO tipos_medico (nombre) VALUES ('Titular'), ('Sustituto');

INSERT INTO tipos_empleado (nombre) VALUES ('Administrativo'), ('ATS');

INSERT INTO especialidades (nombre) VALUES ('Medicina General'), ('Pediatría');

INSERT INTO medicos (nombre, tipo_medico_id, especialidad_id) VALUES
('Karen Escobar', 1, 1), ('Duban Bernal', 1, 2), ('Juan Esparza', 2, 1), ('Kendi Franco', 2, 2), ('Paola Herrera', 1, 1), ('Andres Garnica', 2, 1);

INSERT INTO empleados (nombre, tipo_empleado_id) VALUES
('Deysi pinto', 1), ('Alba Mercedez', 2), ('Carmen Villalobos', 1), ('Alejandra perez', 2);

INSERT INTO supervision_empleados_medicos (empleado_id, medico_id) VALUES (1,1), (2,2);

INSERT INTO horarios_consulta (medico_id, dia_semana, horInicial, horFinal) VALUES
(1,'Lunes','08:00:00','12:00:00'), (1,'Miércoles','08:00:00','12:00:00'),
(2,'Martes','09:00:00','13:00:00'), (3,'Jueves','14:00:00','17:00:00'), (4,'Miércoles','07:00:00','10:00:00'),
(5,'Viernes','08:00:00','01:00:00'), (6,'Miercoles','9:00:00','09:30:00');

INSERT INTO sustituciones (medico_sustituto_id, medico_reemplazado_id, fechaInicio, fechaFin) VALUES
(3, 1, DATE_SUB(CURDATE(), INTERVAL 1 DAY), DATE_ADD(CURDATE(), INTERVAL 5 DAY));

INSERT INTO vacaciones (cargo, medico_id, empleado_id, planificados, disfrutados) VALUES
('MEDICO', 1, NULL, 22, 10),
('EMPLEADO', NULL, 1, 24, 12),
('EMPLEADO', NULL, 2, 15, 6);

INSERT INTO pacientes (nombre, medico_asignado_id) VALUES
('Alejandro escobar', 1), ('Eliam Martínez', 1), ('Sofía Alvarez', 2);

INSERT INTO atenciones_medicas (paciente_id, medico_id, fecha_atencion, estado) VALUES
(1,1,CURDATE(),'REALIZADA'), (2,1,CURDATE(),'REALIZADA'), (3,2,CURDATE(),'REALIZADA');

INSERT INTO tipos_medico (nombre) VALUES ('Interino');

INSERT INTO tipos_empleado (nombre) VALUES ('Auxiliar de Enfermería'), ('Celador');

UPDATE horarios_consulta
SET horInicial = '08:00:00', horfinal = '13:00:00'
WHERE medico_id = 5 AND dia_semana = 'Viernes';

INSERT INTO medicos (nombre, tipo_medico_id, especialidad_id) VALUES
('Camila Torres', 3, 1); 

INSERT INTO pacientes (nombre, medico_asignado_id) VALUES
('Mateo Rojas', 1),
('Valeria Gómez', 1),
('Lucas Pérez', 1),
('Isabella Díaz', 1),
('Samuel Castro', 2);

INSERT INTO atenciones_medicas (paciente_id, medico_id, fecha_atencion, estado) VALUES
(4, 1, CURDATE(), 'REALIZADA'),
(5, 1, CURDATE(), 'REALIZADA'),
(6, 1, CURDATE(), 'REALIZADA'),
(7, 1, CURDATE(), 'REALIZADA');

INSERT INTO vacaciones (Cargo, medico_id, empleado_id, planificados, disfrutados) VALUES
('EMPLEADO', NULL, 3, 25, 14),
('MEDICO', 2, NULL, 24, 12);