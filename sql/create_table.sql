------------------------------------------------------------
-- create_table.sql
-- Small schema for the COBOL + DB2 practice project.
-- One table only, keeps it simple for now.
------------------------------------------------------------

CREATE TABLE EMPLOYEE
   (EMP_ID     CHAR(6)      NOT NULL,
    EMP_NAME   CHAR(30)     NOT NULL,
    DEPT_CODE  CHAR(4)      NOT NULL,
    SALARY     DECIMAL(9,2) NOT NULL,
    HIRE_DATE  DATE         NOT NULL,
    PRIMARY KEY (EMP_ID)
   );

-- index on dept code since the program lists employees by dept
CREATE INDEX IX_EMP_DEPT ON EMPLOYEE (DEPT_CODE);
