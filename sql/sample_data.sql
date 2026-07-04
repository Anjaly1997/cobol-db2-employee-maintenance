------------------------------------------------------------
-- sample_data.sql
-- A few test rows so the LIST BY DEPARTMENT option
-- actually shows something when the program runs.
------------------------------------------------------------

INSERT INTO EMPLOYEE (EMP_ID, EMP_NAME, DEPT_CODE, SALARY, HIRE_DATE)
VALUES ('100001','JOHN SMITH               ','IT01', 45000.00, '2019-03-01');

INSERT INTO EMPLOYEE (EMP_ID, EMP_NAME, DEPT_CODE, SALARY, HIRE_DATE)
VALUES ('100002','MARY JONES                ','IT01', 52000.50, '2021-07-15');

INSERT INTO EMPLOYEE (EMP_ID, EMP_NAME, DEPT_CODE, SALARY, HIRE_DATE)
VALUES ('100003','CARLOS RUIZ               ','HR02', 38000.00, '2020-01-10');

INSERT INTO EMPLOYEE (EMP_ID, EMP_NAME, DEPT_CODE, SALARY, HIRE_DATE)
VALUES ('100004','AISHA KHAN                ','HR02', 41250.75, '2022-11-05');

COMMIT;
