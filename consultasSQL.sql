USE medisistema;

-- 1. Número de pacientes atendidos por cada médico
SELECT
    m.id,
    m.nombre AS medico,
    COUNT(DISTINCT a.paciente_id) AS pacientes_atendidos
FROM medicos m
LEFT JOIN atenciones_medicas a
    ON m.id = a.medico_id AND a.estado = 'REALIZADA'
GROUP BY m.id, m.nombre
ORDER BY pacientes_atendidos DESC, m.nombre ASC;

-- 2. Total de días de vacaciones planificadas y disfrutadas por cada empleado
SELECT
    e.id,
    e.nombre AS empleado,
    COALESCE(SUM(v.planificados), 0) AS total_dias_planificados,
    COALESCE(SUM(v.disfrutados), 0) AS total_dias_disfrutados
FROM empleados e
LEFT JOIN vacaciones v
    ON e.id = v.empleado_id AND v.Cargo = 'EMPLEADO'
GROUP BY e.id, e.nombre
ORDER BY total_dias_planificados DESC, e.nombre ASC;

-- 3. Médicos con mayor cantidad de horas de consulta en la semana
SELECT
    m.id,
    m.nombre AS medico,
    tm.nombre AS tipo_medico,
    ROUND(COALESCE(SUM(TIMESTAMPDIFF(MINUTE, h.horInicial, h.horfinal)) / 60.0, 0), 2) AS horas_semanales
FROM medicos m
JOIN tipos_medico tm ON m.tipo_medico_id = tm.id
LEFT JOIN horarios_consulta h ON m.id = h.medico_id
GROUP BY m.id, m.nombre, tm.nombre
ORDER BY horas_semanales DESC, m.nombre ASC;

-- 4. Número de sustituciones realizadas por cada médico sustituto
SELECT
    m.id,
    m.nombre AS medico_sustituto,
    COUNT(s.id) AS sustituciones_realizadas
FROM medicos m
JOIN tipos_medico tm ON m.tipo_medico_id = tm.id
LEFT JOIN sustituciones s ON m.id = s.medico_sustituto_id
WHERE tm.nombre = 'Sustituto'
GROUP BY m.id, m.nombre
ORDER BY sustituciones_realizadas DESC, m.nombre ASC;

-- 5. Número de médicos que están actualmente en sustitución
SELECT
    COUNT(DISTINCT medico_sustituto_id) AS medicos_actualmente_en_sustitucion
FROM sustituciones
WHERE CURDATE() BETWEEN fechaInicio AND fechaFin;

-- 6. Horas totales de consulta por médico por día de la semana
SELECT
    m.id,
    m.nombre AS medico,
    h.dia_semana,
    ROUND(SUM(TIMESTAMPDIFF(MINUTE, h.horInicial, h.horfinal)) / 60.0, 2) AS horas_dia
FROM horarios_consulta h
JOIN medicos m ON h.medico_id = m.id
GROUP BY m.id, m.nombre, h.dia_semana
ORDER BY m.nombre ASC, FIELD(h.dia_semana, 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo');

-- 7. Médico con mayor cantidad de pacientes asignados
SELECT
    m.id,
    m.nombre AS medico,
    tm.nombre AS tipo_medico,
    COUNT(p.id) AS pacientes_asignados
FROM medicos m
JOIN tipos_medico tm ON m.tipo_medico_id = tm.id
LEFT JOIN pacientes p ON m.id = p.medico_asignado_id
GROUP BY m.id, m.nombre, tm.nombre
ORDER BY pacientes_asignados DESC, m.nombre ASC
LIMIT 1;

-- 8. Empleados con más de 10 días de vacaciones disfrutadas
SELECT
    e.id,
    e.nombre AS empleado,
    SUM(v.disfrutados) AS dias_disfrutados
FROM empleados e
JOIN vacaciones v
    ON e.id = v.empleado_id AND v.Cargo = 'EMPLEADO'
GROUP BY e.id, e.nombre
HAVING SUM(v.disfrutados) > 10
ORDER BY dias_disfrutados DESC;

-- 9. Médicos que actualmente están realizando una sustitución
SELECT DISTINCT
    ms.id,
    ms.nombre AS medico_sustituto,
    mr.nombre AS medico_reemplazado,
    s.fechaInicio,
    s.fechaFin
FROM sustituciones s
JOIN medicos ms ON s.medico_sustituto_id = ms.id
JOIN medicos mr ON s.medico_reemplazado_id = mr.id
WHERE CURDATE() BETWEEN s.fechaInicio AND s.fechaFin
ORDER BY ms.nombre ASC;

-- 10. Promedio de horas de consulta por médico por día de la semana
SELECT
    m.id,
    m.nombre AS medico,
    h.dia_semana,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, h.horInicial, h.horfinal)) / 60.0, 2) AS promedio_horas_dia
FROM horarios_consulta h
JOIN medicos m ON h.medico_id = m.id
GROUP BY m.id, m.nombre, h.dia_semana
ORDER BY m.nombre ASC, FIELD(h.dia_semana, 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo');

-- 11. Empleados con mayor número de pacientes atendidos por los médicos bajo su supervisión
SELECT
    e.id,
    e.nombre AS empleado_supervisor,
    te.nombre AS tipo_empleado,
    COUNT(DISTINCT a.paciente_id) AS pacientes_atendidos_supervisados
FROM empleados e
JOIN tipos_empleado te ON e.tipo_empleado_id = te.id
LEFT JOIN supervision_empleados_medicos sem ON e.id = sem.empleado_id
LEFT JOIN medicos m ON sem.medico_id = m.id
LEFT JOIN atenciones_medicas a
    ON m.id = a.medico_id AND a.estado = 'REALIZADA'
GROUP BY e.id, e.nombre, te.nombre
ORDER BY pacientes_atendidos_supervisados DESC, e.nombre ASC;

-- 12. Médicos con más de 5 pacientes y total de horas de consulta en la semana
WITH horas_semana AS (
    SELECT
        medico_id,
        ROUND(COALESCE(SUM(TIMESTAMPDIFF(MINUTE, horInicial, horfinal)) / 60.0, 0), 2) AS total_horas_semana
    FROM horarios_consulta
    GROUP BY medico_id
),
conteo_pacientes AS (
    SELECT
        medico_asignado_id AS medico_id,
        COUNT(id) AS total_pacientes
    FROM pacientes
    GROUP BY medico_asignado_id
)
SELECT
    m.id,
    m.nombre AS medico,
    cp.total_pacientes,
    COALESCE(hs.total_horas_semana, 0) AS total_horas_semana
FROM medicos m
JOIN conteo_pacientes cp ON m.id = cp.medico_id
LEFT JOIN horas_semana hs ON m.id = hs.medico_id
WHERE cp.total_pacientes > 5
ORDER BY cp.total_pacientes DESC, total_horas_semana DESC;

-- 13. Total de días de vacaciones planificadas y disfrutadas por cada tipo de empleado
SELECT
    te.id,
    te.nombre AS tipo_empleado,
    COALESCE(SUM(v.planificados), 0) AS total_dias_planificados,
    COALESCE(SUM(v.disfrutados), 0) AS total_dias_disfrutados
FROM tipos_empleado te
LEFT JOIN empleados e ON te.id = e.tipo_empleado_id
LEFT JOIN vacaciones v
    ON e.id = v.empleado_id AND v.Cargo = 'EMPLEADO'
GROUP BY te.id, te.nombre
ORDER BY total_dias_planificados DESC, te.nombre ASC;

-- 14. Total de pacientes por cada tipo de médico
SELECT
    tm.id,
    tm.nombre AS tipo_medico,
    COUNT(p.id) AS total_pacientes
FROM tipos_medico tm
LEFT JOIN medicos m ON tm.id = m.tipo_medico_id
LEFT JOIN pacientes p ON m.id = p.medico_asignado_id
GROUP BY tm.id, tm.nombre
ORDER BY total_pacientes DESC;

-- 15. Total de horas de consulta por médico y día de la semana
SELECT
    m.id,
    m.nombre AS medico,
    h.dia_semana,
    ROUND(COALESCE(SUM(TIMESTAMPDIFF(MINUTE, h.horInicial, h.horfinal)) / 60.0, 0), 2) AS total_horas_consulta
FROM medicos m
LEFT JOIN horarios_consulta h ON m.id = h.medico_id
GROUP BY m.id, m.nombre, h.dia_semana
ORDER BY m.nombre ASC, FIELD(h.dia_semana, 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo');

-- 16. Número de sustituciones por tipo de médico
SELECT
    tm.id,
    tm.nombre AS tipo_medico,
    COUNT(s.id) AS numero_sustituciones
FROM tipos_medico tm
LEFT JOIN medicos m ON tm.id = m.tipo_medico_id
LEFT JOIN sustituciones s ON m.id = s.medico_sustituto_id
GROUP BY tm.id, tm.nombre
ORDER BY numero_sustituciones DESC;

-- 17. Total de pacientes por médico y por especialidad
SELECT
    e.nombre AS especialidad,
    m.id,
    m.nombre AS medico,
    COUNT(p.id) AS total_pacientes
FROM medicos m
JOIN especialidades e ON m.especialidad_id = e.id
LEFT JOIN pacientes p ON m.id = p.medico_asignado_id
GROUP BY e.nombre, m.id, m.nombre
ORDER BY e.nombre ASC, total_pacientes DESC;

-- 18. Empleados y médicos con más de 20 días de vacaciones planificadas
SELECT
    cargo,
    id_persona,
    nombre,
    total_dias_planificados
FROM (
    SELECT
        'EMPLEADO' AS cargo,
        e.id AS id_persona,
        e.nombre,
        COALESCE(SUM(v.planificados), 0) AS total_dias_planificados
    FROM empleados e
    JOIN vacaciones v
        ON e.id = v.empleado_id AND v.Cargo = 'EMPLEADO'
    GROUP BY e.id, e.nombre
    HAVING SUM(v.planificados) > 20

    UNION ALL

    SELECT
        'MEDICO' AS cargo,
        m.id AS id_persona,
        m.nombre,
        COALESCE(SUM(v.planificados), 0) AS total_dias_planificados
    FROM medicos m
    JOIN vacaciones v
        ON m.id = v.medico_id AND v.Cargo = 'MEDICO'
    GROUP BY m.id, m.nombre
    HAVING SUM(v.planificados) > 20
) AS personas_vacaciones
ORDER BY total_dias_planificados DESC, nombre ASC;

-- 19. Médicos con el mayor número de pacientes actualmente en sustitución
SELECT
    ms.id AS id_medico_sustituto,
    ms.nombre AS medico_sustituto,
    mr.id AS id_medico_reemplazado,
    mr.nombre AS medico_reemplazado,
    COUNT(p.id) AS pacientes_en_sustitucion
FROM sustituciones s
JOIN medicos ms ON s.medico_sustituto_id = ms.id
JOIN medicos mr ON s.medico_reemplazado_id = mr.id
LEFT JOIN pacientes p ON p.medico_asignado_id = mr.id
WHERE CURDATE() BETWEEN s.fechaInicio AND s.fechaFin
GROUP BY
    ms.id, ms.nombre,
    mr.id, mr.nombre
ORDER BY pacientes_en_sustitucion DESC;

-- 20. Total de horas de consulta por especialidad y día de la semana
SELECT
    e.nombre AS especialidad,
    h.dia_semana,
    ROUND(COALESCE(SUM(TIMESTAMPDIFF(MINUTE, h.horInicial, h.horfinal)) / 60.0, 0), 2) AS total_horas_consulta
FROM especialidades e
LEFT JOIN medicos m ON e.id = m.especialidad_id
LEFT JOIN horarios_consulta h ON m.id = h.medico_id
WHERE h.dia_semana IS NOT NULL
GROUP BY e.nombre, h.dia_semana
ORDER BY e.nombre ASC, FIELD(h.dia_semana, 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo');