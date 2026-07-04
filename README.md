# COBOL + DB2 Employee Maintenance (practice project)

This is a small practice project I built while learning mainframe
COBOL with embedded SQL against DB2. It's intentionally small -
one table, one program, three SQL operations - because the point
was to get the *mechanics* right (precompile -> compile -> link ->
bind -> run, plus SQLCODE checking) before doing anything bigger.

## What it does

`EMPMAINT` is a menu program against a single `EMPLOYEE` table:

1. Add a new employee (`INSERT`)
2. List employees in a department (`DECLARE CURSOR` + `FETCH` loop)
3. Update an employee's salary (`UPDATE`)
4. Exit

Every `EXEC SQL` block is followed by an `SQLCODE` check. That's the
main thing I was practicing - a lot of tutorials skip the error
handling, but on a real job that's most of the code.

## Project layout

```
cobol-db2-project/
├── sql/
│   ├── create_table.sql   -- DDL for the EMPLOYEE table
│   └── sample_data.sql    -- a few rows to test with
├── cobol/
│   └── EMPMAINT.cbl       -- the program
├── jcl/
│   ├── EMPPRECO.jcl       -- precompile + compile + link-edit
│   ├── EMPBIND.jcl        -- bind DBRM into package + plan
│   └── EMPRUN.jcl         -- run the program under DB2
└── README.md
```

## The table

```sql
CREATE TABLE EMPLOYEE
   (EMP_ID     CHAR(6)      NOT NULL,
    EMP_NAME   CHAR(30)     NOT NULL,
    DEPT_CODE  CHAR(4)      NOT NULL,
    SALARY     DECIMAL(9,2) NOT NULL,
    HIRE_DATE  DATE         NOT NULL,
    PRIMARY KEY (EMP_ID)
   );
```

Kept it flat on purpose (no VARCHAR, no foreign keys yet) so the
host variable declarations in COBOL stay simple - `CHAR` columns map
straight onto `PIC X(n)`, no length-indicator pair to worry about.

## How to build it on a real mainframe / z/OS system

1. **Create the table.** Run `sql/create_table.sql` and
   `sql/sample_data.sql` through SPUFI or a DB2 client.
2. **Precompile + compile + link.** Submit `jcl/EMPPRECO.jcl`.
   This runs `DSNHPC` (the DB2 precompiler) to pull the SQL out of
   the COBOL source into a DBRM, then compiles the leftover COBOL
   with `IGYCRCTL`, then link-edits it into a load module.
3. **Bind.** Submit `jcl/EMPBIND.jcl`. This turns the DBRM into a
   package, then a plan. Nothing runs against DB2 without a bound
   plan - this step trips people up the most when they forget it.
4. **Run.** Submit `jcl/EMPRUN.jcl`. `SYSTSIN` calls `RUN PROGRAM`
   under the plan; `SYSIN` at the bottom feeds the menu choices the
   `ACCEPT` statements are waiting for.

> Dataset names (`STUD01.*`, `DSN910.*`, plan/package names) are
> placeholders - swap them for whatever your school or lab
> environment actually uses.

## Things I'd still like to add

- A `DELETE` option (haven't practiced that yet)
- Proper `DCLGEN`-generated copybook instead of typing the host
  variables by hand
- Negative SQLCODE handling beyond -803 (duplicate key) - right now
  most other errors just fall into `WHEN OTHER`
