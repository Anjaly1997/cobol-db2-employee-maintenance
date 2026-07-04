      ******************************************************************
      * PROGRAM-ID : EMPMAINT
      * AUTHOR     : (put your name here)
      * DATE       : 2026
      *
      * WHAT IT DOES
      * ------------
      * Small menu program to practice embedded SQL in COBOL.
      * Talks to one table, EMPLOYEE, and lets the user:
      *   1 - add a new employee     (INSERT)
      *   2 - list employees by dept (cursor SELECT / FETCH loop)
      *   3 - update an employee's salary (UPDATE)
      *   4 - quit
      *
      * Every SQL call checks SQLCODE right after it, because that
      * is basically the whole job of DB2 COBOL programming.
      ******************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMPMAINT.

       ENVIRONMENT DIVISION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      * SQLCA gives us SQLCODE, SQLERRD, etc after every EXEC SQL
           EXEC SQL
               INCLUDE SQLCA
           END-EXEC.

       01  WS-FLAGS.
           05  WS-CONTINUE-FLAG      PIC X VALUE 'Y'.
               88  WS-DONE                  VALUE 'N'.
           05  WS-EOF-SW             PIC X VALUE 'N'.
               88  WS-EOF                   VALUE 'Y'.

       01  WS-CHOICE                 PIC 9(1).

      * host variables - these match the EMPLOYEE table columns
      * one for one, that is what DB2 expects when we use them
      * in an EXEC SQL statement
       01  WS-EMPLOYEE-REC.
           05  WS-EMP-ID             PIC X(6).
           05  WS-EMP-NAME           PIC X(30).
           05  WS-DEPT-CODE          PIC X(4).
           05  WS-SALARY             PIC S9(7)V99 COMP-3.
           05  WS-HIRE-DATE          PIC X(10).

       01  WS-SALARY-DISP            PIC ZZZ,ZZ9.99.

       01  WS-ROWS-AFFECTED          PIC S9(9) COMP.

       PROCEDURE DIVISION.

       0000-MAIN.
           DISPLAY '======================================='
           DISPLAY '  EMPLOYEE MAINTENANCE - EMPMAINT START '
           DISPLAY '======================================='

           PERFORM UNTIL WS-DONE
               PERFORM 1000-SHOW-MENU
               PERFORM 2000-PROCESS-CHOICE
           END-PERFORM

           DISPLAY 'PROGRAM FINISHED. BYE.'
           STOP RUN.

       1000-SHOW-MENU.
           DISPLAY ' '
           DISPLAY '1 - ADD NEW EMPLOYEE'
           DISPLAY '2 - LIST EMPLOYEES BY DEPARTMENT'
           DISPLAY '3 - UPDATE EMPLOYEE SALARY'
           DISPLAY '4 - EXIT'
           DISPLAY 'ENTER CHOICE : ' WITH NO ADVANCING
           ACCEPT WS-CHOICE.

       2000-PROCESS-CHOICE.
           EVALUATE WS-CHOICE
               WHEN 1
                   PERFORM 3000-ADD-EMPLOYEE
               WHEN 2
                   PERFORM 4000-LIST-BY-DEPT
               WHEN 3
                   PERFORM 5000-UPDATE-SALARY
               WHEN 4
                   MOVE 'N' TO WS-CONTINUE-FLAG
               WHEN OTHER
                   DISPLAY 'NOT A VALID CHOICE, TRY AGAIN'
           END-EVALUATE.

      *-----------------------------------------------------------*
      * OPTION 1 - INSERT
      *-----------------------------------------------------------*
       3000-ADD-EMPLOYEE.
           DISPLAY 'EMPLOYEE ID (6 CHARS)   : ' WITH NO ADVANCING
           ACCEPT WS-EMP-ID
           DISPLAY 'EMPLOYEE NAME           : ' WITH NO ADVANCING
           ACCEPT WS-EMP-NAME
           DISPLAY 'DEPT CODE (4 CHARS)     : ' WITH NO ADVANCING
           ACCEPT WS-DEPT-CODE
           DISPLAY 'SALARY (EX: 45000.00)   : ' WITH NO ADVANCING
           ACCEPT WS-SALARY
           DISPLAY 'HIRE DATE (YYYY-MM-DD)  : ' WITH NO ADVANCING
           ACCEPT WS-HIRE-DATE

           EXEC SQL
               INSERT INTO EMPLOYEE
                   (EMP_ID, EMP_NAME, DEPT_CODE, SALARY, HIRE_DATE)
               VALUES
                   (:WS-EMP-ID, :WS-EMP-NAME, :WS-DEPT-CODE,
                    :WS-SALARY, :WS-HIRE-DATE)
           END-EXEC

           EVALUATE SQLCODE
               WHEN 0
                   DISPLAY 'EMPLOYEE ADDED OK.'
               WHEN -803
                   DISPLAY 'ERROR - THAT EMPLOYEE ID ALREADY EXISTS'
               WHEN OTHER
                   DISPLAY 'INSERT FAILED, SQLCODE = ' SQLCODE
           END-EVALUATE.

      *-----------------------------------------------------------*
      * OPTION 2 - CURSOR SELECT / FETCH LOOP
      *-----------------------------------------------------------*
       4000-LIST-BY-DEPT.
           DISPLAY 'DEPT CODE TO LIST : ' WITH NO ADVANCING
           ACCEPT WS-DEPT-CODE
           MOVE 'N' TO WS-EOF-SW

           EXEC SQL
               DECLARE CSR1 CURSOR FOR
                   SELECT EMP_ID, EMP_NAME, DEPT_CODE,
                          SALARY, HIRE_DATE
                     FROM EMPLOYEE
                    WHERE DEPT_CODE = :WS-DEPT-CODE
                    ORDER BY EMP_ID
           END-EXEC

           EXEC SQL
               OPEN CSR1
           END-EXEC

           IF SQLCODE NOT = 0
               DISPLAY 'OPEN CURSOR FAILED, SQLCODE = ' SQLCODE
           ELSE
               DISPLAY ' '
               DISPLAY 'ID     NAME                           '
                       'DEPT  SALARY      HIRE DATE'
               PERFORM UNTIL WS-EOF
                   EXEC SQL
                       FETCH CSR1
                       INTO :WS-EMP-ID, :WS-EMP-NAME,
                            :WS-DEPT-CODE, :WS-SALARY,
                            :WS-HIRE-DATE
                   END-EXEC

                   EVALUATE SQLCODE
                       WHEN 0
                           MOVE WS-SALARY TO WS-SALARY-DISP
                           DISPLAY WS-EMP-ID ' ' WS-EMP-NAME ' '
                                   WS-DEPT-CODE ' '
                                   WS-SALARY-DISP ' '
                                   WS-HIRE-DATE
                       WHEN 100
                           MOVE 'Y' TO WS-EOF-SW
                       WHEN OTHER
                           DISPLAY 'FETCH ERROR, SQLCODE = ' SQLCODE
                           MOVE 'Y' TO WS-EOF-SW
                   END-EVALUATE
               END-PERFORM

               EXEC SQL
                   CLOSE CSR1
               END-EXEC
           END-IF.

      *-----------------------------------------------------------*
      * OPTION 3 - UPDATE
      *-----------------------------------------------------------*
       5000-UPDATE-SALARY.
           DISPLAY 'EMPLOYEE ID TO UPDATE : ' WITH NO ADVANCING
           ACCEPT WS-EMP-ID
           DISPLAY 'NEW SALARY            : ' WITH NO ADVANCING
           ACCEPT WS-SALARY

           EXEC SQL
               UPDATE EMPLOYEE
                  SET SALARY = :WS-SALARY
                WHERE EMP_ID = :WS-EMP-ID
           END-EXEC

           MOVE SQLERRD(3) TO WS-ROWS-AFFECTED

           EVALUATE SQLCODE
               WHEN 0
                   IF WS-ROWS-AFFECTED = 0
                       DISPLAY 'NO EMPLOYEE FOUND WITH THAT ID'
                   ELSE
                       DISPLAY 'SALARY UPDATED OK'
                   END-IF
               WHEN OTHER
                   DISPLAY 'UPDATE FAILED, SQLCODE = ' SQLCODE
           END-EVALUATE.
