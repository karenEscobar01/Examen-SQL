# MediSistema

Base de datos relacional para gestionar médicos, empleados, pacientes, horarios, sustituciones, vacaciones y atenciones médicas. El proyecto incluye el script de creación y datos de ejemplo, un conjunto de 20 consultas y el modelo visual EER.

## Requisitos

- MySQL 8.0.16 o posterior: las consultas usan CTE y esta versión aplica las restricciones `CHECK` del esquema.
- MySQL Workbench para seguir los pasos siguientes.

## Ejecución en MySQL Workbench

1. Inicia MySQL Server, abre MySQL Workbench y conéctate a la instancia donde crearás la base de datos.
2. Selecciona **File > Open SQL Script...** y abre `Creacion de Base de datos.sql` desde la raíz del proyecto.
3. Ejecuta el script completo con el botón del rayo (**Execute**) o con **Ctrl+Shift+Enter**. Crea `medisistema`, las tablas y sus restricciones, y carga los datos de ejemplo.
4. En **SCHEMAS**, refresca la lista si hace falta y comprueba que aparezca `medisistema`.
5. Abre `consultasSQL.sql` en una pestaña conectada a la misma instancia y ejecuta el script completo. Este selecciona `medisistema` y ejecuta las 20 consultas.

> El script de creación no es idempotente: si `medisistema` ya existe, `CREATE DATABASE medisistema` puede fallar. Para empezar de nuevo, elimina la base de datos existente solo si estás seguro de que ya no necesitas sus datos y luego vuelve a ejecutar el script.

## Modelo lógico

Todas las tablas tienen una clave primaria `id INT AUTO_INCREMENT`. Las claves foráneas son `INT` y mantienen la integridad referencial; sus campos son `NOT NULL` salvo que se indique lo contrario.

| Entidad | Atributos (además de `id`) |
|---|---|
| `tipos_medico` | `nombre VARCHAR(40) NOT NULL` |
| `tipos_empleado` | `nombre VARCHAR(50) NOT NULL` |
| `especialidades` | `nombre VARCHAR(80) NOT NULL` |
| `medicos` | `nombre VARCHAR(100)`, `telefono VARCHAR(20)`, `direccion VARCHAR(150)`, `fecha_ingreso DATE`, `tipo_medico_id`, `especialidad_id` |
| `empleados` | `telefono VARCHAR(20)`, `nombre VARCHAR(100)`, `direccion VARCHAR(150)`, `fecha_ingreso DATE`, `tipo_empleado_id` |
| `supervision_empleados_medicos` | `empleado_id`, `medico_id` |
| `horarios_consulta` | `medico_id`, `dia_semana VARCHAR(15)`, `horInicial TIME`, `horfinal TIME` |
| `sustituciones` | `medico_sustituto_id`, `medico_reemplazado_id`, `fechaInicio DATE`, `fechaFin DATE` |
| `vacaciones` | `Cargo ENUM('MEDICO','EMPLEADO')`, `fecha_inicio DATE`, `fecha_fin DATE`, `medico_id NULL`, `empleado_id NULL`, `planificados INT`, `disfrutados INT` |
| `pacientes` | `nombre VARCHAR(100)`, `telefono VARCHAR(20)`, `direccion VARCHAR(150)`, `medico_asignado_id`, `fecha_ingreso DATE` |
| `atenciones_medicas` | `paciente_id`, `medico_id`, `fecha_atencion DATE`, `estado VARCHAR(20) NOT NULL DEFAULT 'REALIZADA'` |

Salvo las columnas marcadas como `NULL`, los atributos mostrados son `NOT NULL`. Las tablas `medicos` y `empleados` referencian sus respectivos tipos; cada médico también referencia una especialidad.

### Relaciones y cardinalidades

- `tipos_medico` 1:M `medicos`; `especialidades` 1:M `medicos`; `tipos_empleado` 1:M `empleados`.
- `medicos` 1:M `pacientes` por `pacientes.medico_asignado_id`: cada paciente tiene un único médico asignado obligatorio, y un médico puede tener varios pacientes. Esta asignación **no es** la relación M:N de las atenciones.
- `pacientes` M:N `medicos` a través de `atenciones_medicas`: cada fila registra una atención de un paciente por un médico en una fecha, y un mismo paciente y médico pueden aparecer en múltiples atenciones.
- `empleados` M:N `medicos` a través de `supervision_empleados_medicos`; cada fila registra una asociación de supervisión.
- `medicos` 1:M `horarios_consulta`.
- `sustituciones` referencia a `medicos` dos veces, con roles distintos: sustituto y reemplazado. Un médico puede participar en varias sustituciones en cualquiera de esos roles.
- `vacaciones` puede referenciar a un médico o a un empleado. Aunque `Cargo` indica el tipo de persona, el esquema no incluye una restricción que obligue a que exactamente uno de `medico_id` y `empleado_id` tenga valor o que coincida con `Cargo`.

### Restricciones `CHECK`

- `chk_horas_consulta`: exige que `horfinal > horInicial`.
- `chk_vacaciones_fechas`: exige que `fecha_fin >= fecha_inicio`.

Estas reglas se aplican en MySQL 8.0.16 o posterior. Las demás restricciones principales son claves primarias, claves foráneas, `NOT NULL`, el `DEFAULT` de `atenciones_medicas.estado` y el `ENUM` de `vacaciones.Cargo`; no hay restricciones de unicidad compuesta para las tablas asociativas.

## Diagrama EER

![Diagrama EER de MediSistema](evidencia_Diagrama.png)

El archivo editable de MySQL Workbench también está disponible como `diagrama UML E-R_Examen.mwb`.

## Consultas SQL

Las consultas están en `consultasSQL.sql`. En orden, realizan:

1. Cuenta pacientes atendidos por médico, considerando atenciones realizadas.
2. Suma días de vacaciones planificados y disfrutados por empleado.
3. Calcula horas semanales de consulta por médico.
4. Cuenta sustituciones por médico de tipo sustituto.
5. Cuenta médicos con sustitución vigente.
6. Suma horas de consulta por médico y día de la semana.
7. Muestra el médico con más pacientes asignados.
8. Lista empleados con más de 10 días de vacaciones disfrutados.
9. Detalla médicos que realizan una sustitución vigente y a quién reemplazan.
10. Calcula el promedio de horas de consulta por médico y día.
11. Cuenta pacientes atendidos por médicos supervisados por cada empleado.
12. Lista médicos con más de cinco pacientes asignados y sus horas semanales de consulta.
13. Suma vacaciones planificadas y disfrutadas por tipo de empleado.
14. Cuenta pacientes asignados por tipo de médico.
15. Suma horas de consulta por médico y día de la semana.
16. Cuenta sustituciones por tipo de médico sustituto.
17. Cuenta pacientes por médico y especialidad.
18. Lista empleados y médicos con más de 20 días de vacaciones planificados.
19. Cuenta los pacientes asignados al médico reemplazado en sustituciones vigentes; no filtra atenciones por fecha.
20. Suma horas de consulta por especialidad y día de la semana.

Las consultas que usan `CURDATE()` dependen de la fecha del servidor MySQL; por ello, los resultados de sustituciones vigentes cambian con el tiempo.
