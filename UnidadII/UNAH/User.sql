--Crear nuevo usuario(esquema) con el password "PASSWORD" 
CREATE USER C##DB_UNAH
  IDENTIFIED BY "oracle"
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP;
--asignar cuota ilimitada al tablespace por defecto  
ALTER USER C##DB_UNAH QUOTA UNLIMITED ON USERS;

--Asignar privilegios basicos
GRANT create session TO C##DB_UNAH;
GRANT create table TO C##DB_UNAH;
GRANT create view TO C##DB_UNAH;
GRANT create any trigger TO C##DB_UNAH;
GRANT create any procedure TO C##DB_UNAH;
GRANT create sequence TO C##DB_UNAH;
GRANT create synonym TO C##DB_UNAH;
GRANT create materialized view TO C##DB_UNAH;