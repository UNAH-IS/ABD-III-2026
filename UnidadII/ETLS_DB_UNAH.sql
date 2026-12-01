C##BD_UNAH => Transaccional



C##DWH => Data Warehouse


SELECT *
FROM C##DB_UNAH.TBL_ALUMNOS;

SELECT *
FROM TBL_ALUMNOS;


SELECT * FROM TBL_ALUMNOS_BACKUP;


CREATE OR REPLACE PROCEDURE P_ETL_ALUMNOS AS 
BEGIN
    DELETE FROM TBL_ALUMNOS;

    INSERT INTO TBL_ALUMNOS (
        CODIGO_ALUMNO,
        NUMERO_CUENTA,
        PROMEDIO,
        GENERO,
        CAMPUS,
        TIPO_IDENTIFICACION,
        ESTADO_CIVIL,
        NOMBRE,
        APELLIDO,
        FECHA_NACIMIENTO,
        IDENTIFICACION,
        DIRECCION,
        TELEFONO,
        CORREO_ELECTRONICO,
        CODIGO_LUGAR_NACIMIENTO,
        CODIGO_LUGAR_RESIDENCIA
    ) 
    SELECT   A.CODIGO_ALUMNO, 
                A.NUMERO_CUENTA, 
                A.PROMEDIO,
                C.NOMBRE_GENERO AS GENERO,
                D.NOMBRE_CAMPUS AS CAMPUS,
                E.TIPO_IDENTIFICACION,
                F.NOMBRE_ESTADO_CIVIL AS ESTADO_CIVIL,
                B.NOMBRE,
                B.APELLIDO,
                B.FECHA_NACIMIENTO,
                B.IDENTIDAD AS IDENTIFICACION,
                B.DIRECCION,
                B.TELEFONO,
                B.CORREO_ELECTRONICO,
                B.CODIGO_LUGAR_NACIMIENTO,
                B.CODIGO_LUGAR_RESIDENCIA
        FROM C##DB_UNAH.TBL_ALUMNOS A
        INNER JOIN C##DB_UNAH.TBL_PERSONAS B
        ON A.CODIGO_ALUMNO = B.CODIGO_PERSONA
        LEFT JOIN C##DB_UNAH.TBL_GENEROS C
        ON B.CODIGO_GENERO = C.CODIGO_GENERO
        LEFT JOIN C##DB_UNAH.TBL_CAMPUS D 
        ON B.CODIGO_CAMPUS = D.CODIGO_CAMPUS
        LEFT JOIN C##DB_UNAH.TBL_TIPO_IDENTIFICACION E
        ON B.CODIGO_TIPO_IDENTIFICACION = E.CODIGO_TIPO_IDENTIFICACION
        LEFT JOIN C##DB_UNAH.TBL_ESTADOS_CIVILES F 
        ON B.CODIGO_ESTADO_CIVIL = F.CODIGO_ESTADO_CIVIL;
    COMMIT;

EXCEPTION 
    WHEN OTHERS THEN
        ROLLBACK;
END;



---DESHABILITAR EL CONSTRAINT TBL_ALUMNOS_TBL_LUGARES_FK
ALTER TABLE TBL_ALUMNOS DISABLE CONSTRAINT TBL_ALUMNOS_TBL_LUGARES_FK;



CREATE OR REPLACE PROCEDURE P_ETL_LUGARES AS
BEGIN
    
    EXECUTE IMMEDIATE 'ALTER TABLE TBL_ALUMNOS DISABLE CONSTRAINT TBL_ALUMNOS_TBL_LUGARES_FK';
    
    DELETE FROM TBL_LUGARES;
    --EXTRACT TRANSFORM LOAD
    INSERT INTO TBL_LUGARES (CODIGO_LUGAR,
        NOMBRE_LUGAR,
        CODIGO_LUGAR_2,
        NOMBRE_LUGAR_2,
        CODIGO_LUGAR_3,
        NOMBRE_LUGAR_3
    )
    SELECT A.CODIGO_LUGAR, 
        A.NOMBRE_LUGAR,
            B.CODIGO_LUGAR AS CODIGO_LUGAR_2,
            B.NOMBRE_LUGAR AS NOMBRE_LUGAR_2,
            C.CODIGO_LUGAR AS CODIGO_LUGAR_3,
            C.NOMBRE_LUGAR AS NOMBRE_LUGAR_3
    FROM C##DB_UNAH.TBL_LUGARES A
    LEFT JOIN C##DB_UNAH.TBL_LUGARES B
    ON A.CODIGO_LUGAR_PADRE = B.CODIGO_LUGAR
    LEFT JOIN C##DB_UNAH.TBL_LUGARES C
    ON B.CODIGO_LUGAR_PADRE = C.CODIGO_LUGAR;
    COMMIT;

    EXECUTE IMMEDIATE 'ALTER TABLE TBL_ALUMNOS ENABLE CONSTRAINT TBL_ALUMNOS_TBL_LUGARES_FK';
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
END;
/



---TIPOS DE EXTRACCIONES
--- EXTRACCIONES VOLATILES/COMPLETAS: Datos que cambian con frecuencia y requieren actualizaciones constantes.
--- EXTRACCIONES HISTORICAS INCREMENTALES: Datos que se agregan de manera periódica y se mantienen como un historial.


---MERGE/UPSERT: Combina la inserción y actualización de registros en una sola operación.

CREATE OR REPLACE PROCEDURE P_ETL_ALUMNOS AS 
    V_START_TIME DATE := SYSDATE;
BEGIN
    MERGE INTO TBL_ALUMNOS A
    USING (
        SELECT   A.CODIGO_ALUMNO, 
                    A.NUMERO_CUENTA, 
                    A.PROMEDIO,
                    C.NOMBRE_GENERO AS GENERO,
                    D.NOMBRE_CAMPUS AS CAMPUS,
                    E.TIPO_IDENTIFICACION,
                    F.NOMBRE_ESTADO_CIVIL AS ESTADO_CIVIL,
                    B.NOMBRE,
                    B.APELLIDO,
                    B.FECHA_NACIMIENTO,
                    B.IDENTIDAD AS IDENTIFICACION,
                    B.DIRECCION,
                    B.TELEFONO,
                    B.CORREO_ELECTRONICO,
                    B.CODIGO_LUGAR_NACIMIENTO,
                    B.CODIGO_LUGAR_RESIDENCIA
            FROM C##DB_UNAH.TBL_ALUMNOS A
            INNER JOIN C##DB_UNAH.TBL_PERSONAS B
            ON A.CODIGO_ALUMNO = B.CODIGO_PERSONA
            LEFT JOIN C##DB_UNAH.TBL_GENEROS C
            ON B.CODIGO_GENERO = C.CODIGO_GENERO
            LEFT JOIN C##DB_UNAH.TBL_CAMPUS D 
            ON B.CODIGO_CAMPUS = D.CODIGO_CAMPUS
            LEFT JOIN C##DB_UNAH.TBL_TIPO_IDENTIFICACION E
            ON B.CODIGO_TIPO_IDENTIFICACION = E.CODIGO_TIPO_IDENTIFICACION
            LEFT JOIN C##DB_UNAH.TBL_ESTADOS_CIVILES F 
            ON B.CODIGO_ESTADO_CIVIL = F.CODIGO_ESTADO_CIVIL
    ) B
    ON (A.CODIGO_ALUMNO = B.CODIGO_ALUMNO)
    WHEN MATCHED THEN
        UPDATE SET 
            A.NUMERO_CUENTA = B.NUMERO_CUENTA,
            A.PROMEDIO = B.PROMEDIO,
            A.GENERO = B.GENERO,
            A.CAMPUS = B.CAMPUS,
            A.TIPO_IDENTIFICACION = B.TIPO_IDENTIFICACION,
            A.ESTADO_CIVIL = B.ESTADO_CIVIL,
            A.NOMBRE = B.NOMBRE,
            A.APELLIDO = B.APELLIDO,
            A.FECHA_NACIMIENTO = B.FECHA_NACIMIENTO,
            A.IDENTIFICACION = B.IDENTIFICACION,
            A.DIRECCION = B.DIRECCION,
            A.TELEFONO = B.TELEFONO,
            A.CORREO_ELECTRONICO = B.CORREO_ELECTRONICO,
            A.CODIGO_LUGAR_NACIMIENTO = B.CODIGO_LUGAR_NACIMIENTO,
            A.CODIGO_LUGAR_RESIDENCIA = B.CODIGO_LUGAR_RESIDENCIA
    WHEN NOT MATCHED THEN
        INSERT (
            CODIGO_ALUMNO,
            NUMERO_CUENTA,
            PROMEDIO,
            GENERO,
            CAMPUS,
            TIPO_IDENTIFICACION,
            ESTADO_CIVIL,
            NOMBRE,
            APELLIDO,
            FECHA_NACIMIENTO,
            IDENTIFICACION,
            DIRECCION,
            TELEFONO,
            CORREO_ELECTRONICO,
            CODIGO_LUGAR_NACIMIENTO,
            CODIGO_LUGAR_RESIDENCIA
        )
        VALUES (
            B.CODIGO_ALUMNO,
            B.NUMERO_CUENTA,
            B.PROMEDIO,
            B.GENERO,
            B.CAMPUS,
            B.TIPO_IDENTIFICACION,
            B.ESTADO_CIVIL,
            B.NOMBRE,
            B.APELLIDO,
            B.FECHA_NACIMIENTO,
            B.IDENTIFICACION,
            B.DIRECCION,
            B.TELEFONO,
            B.CORREO_ELECTRONICO,
            B.CODIGO_LUGAR_NACIMIENTO,
            B.CODIGO_LUGAR_RESIDENCIA
        );
    COMMIT;

    -- OBTENER EL NOMBRE DEL PROCEDIMIENTO ALMACENADO Y ENVIARLO DE PARAMETRO
    P_LOG ($$PLSQL_UNIT, 'SUCCESS', V_START_TIME, SYSDATE, 'ETL executed successfully');
EXCEPTION
    WHEN OTHERS THEN
        P_LOG ($$PLSQL_UNIT, 'ERROR', V_START_TIME, SYSDATE, 'ETL execution failed: ' || SQLERRM);
        ROLLBACK;
END;

CREATE OR REPLACE PROCEDURE P_LOG (
    P_PROCEDURE_NAME IN VARCHAR2,
    P_STATUS IN VARCHAR2,
    P_START_TIME IN DATE,
    P_END_TIME IN DATE,
    P_MESSAGE IN VARCHAR2
)
AS
    PRAGMA AUTONOMOUS_TRANSACTION; -- Permite que la transacción sea independiente del bloque principal
BEGIN
    INSERT INTO ETL_LOG (PROCEDURE_NAME, STATUS, START_TIME, END_TIME, MESSAGE)
    VALUES (P_PROCEDURE_NAME, P_STATUS, P_START_TIME, P_END_TIME, P_MESSAGE);
    COMMIT;
END;
/




CREATE TABLE TMP1 (
    CODIGO_ALUMNO NUMBER,
    NOMBRE VARCHAR2(200)
);


CREATE TABLE TMP2 (
    CODIGO_ALUMNO NUMBER,
    NOMBRE VARCHAR2(200)
);


INSERT INTO TMP2 (CODIGO_ALUMNO, NOMBRE)
SELECT *
FROM TMP1;

INSERT INTO TMP1 (CODIGO_ALUMNO, NOMBRE)
VALUES (1, 'Juan Perez');

INSERT INTO TMP1 (CODIGO_ALUMNO, NOMBRE)
VALUES (2, 'Maria Lopez');

INSERT INTO TMP1 (CODIGO_ALUMNO, NOMBRE)
VALUES (3, 'Carlos Martinez');


SELECT *
FROM TMP1;--ORIGEN/FUENTE

SELECT *
FROM TMP2;---DESTINO


COMMIT;

MERGE INTO TMP2 A
USING TMP1 B ---PUEDE SER UNA TABLA O UNA CONSULTA
ON (A.CODIGO_ALUMNO = B.CODIGO_ALUMNO)
WHEN MATCHED THEN ---SIGNIFICA QUE YA EXISTE EL REGISTRO
    UPDATE SET
        A.NOMBRE = B.NOMBRE
WHEN NOT MATCHED THEN
    INSERT (CODIGO_ALUMNO, NOMBRE)
    VALUES (B.CODIGO_ALUMNO, B.NOMBRE);


SELECT *
FROM TBL_LUGARES;

SELECT *
FROM TBL_ALUMNOS;


--PAQUETE DBMS_SCHEDULER jobs

begin
    dbms_scheduler.create_job (
        job_name => 'JOB_ETL_ALUMNOS',
        job_type => 'PLSQL_BLOCK',
        job_action => 'begin P_ETL_ALUMNOS; end;',
        number_of_arguments => 0,
        start_date => sysdate + 1/24/59, -- sysdate + 1 minuto
        job_class => 'DEFAULT_JOB_CLASS', -- Priority Group
        enabled => TRUE,
        auto_drop => TRUE,
        comments => 'JOB de prueba'
    );
end;
/

SELECT *
FROM ALL_TABLES
WHERE OWNER = 'C##DWH';

SELECT *
FROM ALL_VIEWS;

SELECT *
FROM ALL_PROCEDURES
WHERE OWNER = 'C##DWH';

--CONSULTAR EL CODIGO DE UN PROCEDIMIENTO ALMACENADO
SELECT TEXT
FROM ALL_SOURCE
WHERE NAME = 'P_ETL_ALUMNOS'
AND TYPE = 'PROCEDURE'
ORDER BY LINE;

SELECT *
FROM ALL_SCHEDULER_JOBS
WHERE OWNER = 'C##DWH';

TRUNCATE TABLE TBL_ALUMNOS;

SELECT *
FROM TBL_ALUMNOS;




-- intervalo diario
begin
    dbms_scheduler.create_schedule (
        schedule_name => 'INTERVALO_DIARIO',
        start_date=> sysdate,
        repeat_interval=> 'FREQ=DAILY;BYDAY=MON,TUE,WED,THU,FRI,SAT,SUN;BYHOUR=20;',
        comments=>'Ejecucion: Todos los dias a las 20:00'
    );
end;
/

-- intervalo cada hora
begin
    dbms_scheduler.create_schedule(
        schedule_name => 'INTERVALO_CADA_HORA',
        start_date => sysdate,
        repeat_interval => 'freq=HOURLY;interval=1',
        comments => 'Ejecucion: cada hora'
    );
end;
/

-- intervalo cada 10 minutos
begin
    dbms_scheduler.create_schedule(
        schedule_name => 'INTERVALO_CADA_10_MINUTOS',
        start_date => sysdate,
        repeat_interval => 'freq=MINUTELY;interval=10',
        comments => 'Ejecucion: cada 10 minutos'
    );
end;
/


-- intervalo cada 10 minutos
begin
    dbms_scheduler.create_schedule(
        schedule_name => 'INTERVALO_CADA_1_MINUTOS',
        start_date => sysdate,
        repeat_interval => 'freq=MINUTELY;interval=1',
        comments => 'Ejecucion: cada 1 minuto'
    );
end;
/


-- todos los viernes a las 14:00
begin
    dbms_scheduler.create_schedule(
        schedule_name => 'INTERVALO_VIERNES_1400',
        start_date=> sysdate,
        repeat_interval=> 'FREQ=DAILY; BYDAY=FRI; BYHOUR=14;',
        comments=>'Ejecucion: Cada viernes a las 14:00'
    );
end;
/


SELECT TRUNC(SYSDATE)
FROM DUAL;

SELECT *
FROM ALL_SCHEDULER_SCHEDULES
WHERE OWNER = 'C##DWH';


begin
    dbms_scheduler.create_program (
        program_name=> 'PROG_ETL_ALUMNOS',
        program_type=> 'PLSQL_BLOCK',
        program_action=> 'begin P_ETL_ALUMNOS; end;',
        enabled=>true,
        comments=>'PROGRAMA PARA EL ETL DE ALUMNOS'
    );
end;

SELECT *
FROM ALL_SCHEDULER_PROGRAMS
WHERE OWNER = 'C##DWH';


begin
    dbms_scheduler.create_job (
        job_name => 'JOB_PROG_ETL_ALUMNOS',
        program_name=> 'PROG_ETL_ALUMNOS',
        schedule_name=>'INTERVALO_CADA_1_MINUTOS',
        enabled=>true,
        auto_drop=>false,
        comments=>'Job que ejecuta el procedimiento P_ETL_ALUMNOS cada 1 minuto'
    );
end;
/

select *
from ALL_SCHEDULER_JOBS
where OWNER = 'C##DWH';


CREATE TABLE ETL_LOG (
    log_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    PROCEDURE_NAME VARCHAR2(100),
    STATUS VARCHAR2(50),
    start_time DATE,
    end_time DATE,
    message VARCHAR2(4000)
);



select log_id, PROCEDURE_NAME, STATUS, 
        to_char(start_time, 'YYYY-MM-DD HH24:MI:SS') as start_time, 
        to_char(end_time, 'YYYY-MM-DD HH24:MI:SS') as end_time, 
        message
from ETL_LOG;


TRUNCATE TABLE ETL_LOG;





select trunc(fecha), count(*)
from C##DB_UNAH.TBL_FACTURAS
group by trunc(fecha);


CREATE TABLE "TBL_FACTURAS" 
   (	"CODIGO_FACTURA" NUMBER, 
	"FECHA" DATE, 
	"NOMBRE_CLIENTE" VARCHAR2(500 BYTE), 
	"SUBTOTAL" NUMBER, 
	"TOTAL" NUMBER, 
	"IMPUESTO" NUMBER, 
	"DESCUENTO" NUMBER
   );

SELECT *
FROM TBL_FACTURAS;

SELECT *
from C##DB_UNAH.TBL_FACTURAS;


--EXTRACCION INCREMENTAL DE UNA TABLA TRANSACCIONAL
CREATE OR REPLACE PROCEDURE P_ETL_FACTURAS AS
    V_FECHA_INICIO DATE;
    V_FECHA_FIN DATE := TRUNC(SYSDATE - 1);
BEGIN
    SELECT TRUNC(MAX(FECHA)) + 1 
    INTO V_FECHA_INICIO
    FROM TBL_FACTURAS;
    
    IF (V_FECHA_INICIO IS NULL) THEN
        --LA FECHA INICIAL SERÍA LA FECHA MINIMA DE LA TABLA ORIGEN
        SELECT TRUNC(MIN(FECHA)) 
        INTO V_FECHA_INICIO
        FROM C##DB_UNAH.TBL_FACTURAS;
    END IF;

    DBMS_OUTPUT.PUT_LINE('V_FECHA_INICIO: ' || TO_CHAR(V_FECHA_INICIO, 'YYYY-MM-DD'));
    DBMS_OUTPUT.PUT_LINE('V_FECHA_FIN: ' || TO_CHAR(V_FECHA_FIN, 'YYYY-MM-DD'));

    INSERT INTO TBL_FACTURAS (
            CODIGO_FACTURA,
            FECHA,
            NOMBRE_CLIENTE,
            SUBTOTAL,
            TOTAL,
            IMPUESTO,
            DESCUENTO
        ) 
        SELECT CODIGO_FACTURA,
            FECHA,
            NOMBRE_CLIENTE,
            SUBTOTAL,
            TOTAL,
            IMPUESTO,
            DESCUENTO
    FROM C##DB_UNAH.TBL_FACTURAS
    WHERE FECHA BETWEEN V_FECHA_INICIO AND V_FECHA_FIN;
    COMMIT;
END;


BEGIN 
    P_ETL_FACTURAS;
END;

TRUNCATE TABLE TBL_FACTURAS;
SELECT COUNT(*)
FROM TBL_FACTURAS;


select trunc(fecha), count(*)
from TBL_FACTURAS
group by trunc(fecha);

CREATE TABLE TBL_FACTURAS (
    factura_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    fecha DATE,
    total NUMBER(10,2),
    impuesto NUMBER(10,2)
);

---ejemplo de como insertar registros aleatorios en la tabla TBL_FACTURAS
for i in 1..365 loop
    for j in 1..10 loop
        insert into TBL_FACTURAS (fecha, total, impuesto)
        values (sysdate + &i - 1, round(dbms_random.value(100, 1000), 2), round(dbms_random.value(10, 100), 2));
    end loop;   
end loop;


select dbms_random.value(100, 1000)
from dual;

select dbms_random.string('x', 10)
from dual;