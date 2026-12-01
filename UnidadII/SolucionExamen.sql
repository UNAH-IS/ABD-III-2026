--1. Desarrolle un trigger que se active antes de insertar un nuevo pago en la tabla pagos. Este trigger
--debe verificar que el usuario correspondiente exista y que no tenga ya un pago registrado para el
--mismo plan dentro del mismo mes. En caso de que ya exista un pago así, debe lanzar un error e
--impedir la inserción. Además, si el pago es válido, el trigger debe actualizar automáticamente el
--campo id_plan del usuario en la tabla usuarios para reflejar el nuevo plan. Utilice excepciones
--personalizadas y parámetros de salida para informar sobre el resultado de la ejecución.

SELECT *
FROM PAGOS;

SELECT *
FROM USUARIOS;

SELECT *
FROM PLANES;


INSERT INTO PAGOS (
    ID_PAGO,
    ID_USUARIO,
    ID_PLAN,
    FECHA_PAGO
) VALUES ( 1, 1, 2, SYSDATE);


CREATE OR REPLACE TRIGGER TRG_VERIFICAR_PAGOS 
BEFORE INSERT ON PAGOS
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    -- Verificar que el usuario exista
    SELECT COUNT(*)
    INTO v_count
    FROM USUARIOS
    WHERE ID_USUARIO = :NEW.ID_USUARIO;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'El usuario no existe.');
    END IF;

    -- Verificar que no exista un pago para el mismo plan en el mismo mes
    SELECT COUNT(*)
    INTO v_count
    FROM PAGOS
    WHERE ID_USUARIO = :NEW.ID_USUARIO
      AND ID_PLAN = :NEW.ID_PLAN
      AND TO_CHAR(FECHA_PAGO, 'YYYY-MM') = TO_CHAR(:NEW.FECHA_PAGO, 'YYYY-MM');

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Ya existe un pago para este plan en el mismo mes.');
    END IF;

    -- Actualizar el plan del usuario
    UPDATE USUARIOS
    SET ID_PLAN = :NEW.ID_PLAN
    WHERE ID_USUARIO = :NEW.ID_USUARIO;
END;
/

SELECT *
FROM PAGOS;

SELECT *
FROM USUARIOS;

   --2. Cree un procedimiento almacenado que revise las canciones sin reproducciones en los últimos 12
--meses y las etiquete como inactivas agregando un texto al inicio del campo título, por ejemplo:
--[INACTIVA]. Este procedimiento debe ejecutarse automáticamente cada tres meses mediante un
--job calendarizado. Asegúrese de que no se vuelva a anteponer el texto si ya está presente. (Ejemplo
--de frecuencia de ejecución cada mes: FREQ=MONTHLY;INTERVAL=3)

SELECT *
FROM REPRODUCCIONES
WHERE FECHA_REPRODUCCION < ADD_MONTHS(SYSDATE, -12);


SELECT ADD_MONTHS(SYSDATE, -12)
FROM DUAL;

SELECT A.*, MONTHS_BETWEEN(FECHA_REPRODUCCION, ADD_MONTHS(SYSDATE, -12))
FROM REPRODUCCIONES A;

SELECT *
FROM CANCIONES 
WHERE ID_CANCION NOT IN (
    SELECT ID_CANCION
    FROM REPRODUCCIONES
    WHERE FECHA_REPRODUCCION BETWEEN ADD_MONTHS(SYSDATE, -12) AND SYSDATE
);

UPDATE CANCIONES 
SET TITULO = '[INACTIVA] ' || TITULO
WHERE ID_CANCION NOT IN (
    SELECT ID_CANCION
    FROM REPRODUCCIONES
    WHERE FECHA_REPRODUCCION BETWEEN ADD_MONTHS(SYSDATE, -12) AND SYSDATE
)
AND NOT TITULO LIKE '[INACTIVA] %';


SELECT *
FROM CANCIONES;

--3. Diseñe un trigger que se ejecute antes de actualizar o eliminar un género musical de la tabla
--generos_musicales. El trigger debe verificar si existen canciones asociadas al género. Si existen, se
--debe impedir la operación y mostrar un mensaje de error indicando que no es posible modificar o
--eliminar un género que tiene canciones vinculadas. Si no existen canciones con ese género, se
--permite la operación normalmente.
