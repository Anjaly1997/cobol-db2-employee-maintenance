//STUD01B  JOB (ACCT),'BIND PKG+PLAN',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID
//*--------------------------------------------------------------
//* EMPBIND - binds the DBRM produced by the precompile step
//*           into a package, then into a plan.
//* Run this AFTER EMPPRECO finishes clean.
//*--------------------------------------------------------------
//BINDPKG  EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD DSN=DSN910.SDSNLOAD,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DSN1)
  BIND PACKAGE(STUD01P) MEMBER(EMPMAINT) -
       LIBRARY('STUD01.DBRMLIB.DATA')    -
       ACTION(REPLACE) ISOLATION(CS) VALIDATE(BIND)
  END
/*
//*
//BINDPLAN EXEC PGM=IKJEFT01,DYNAMNBR=20,COND=(4,LT,BINDPKG)
//STEPLIB  DD DSN=DSN910.SDSNLOAD,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DSN1)
  BIND PLAN(STUD01PL) PKLIST(STUD01P.*) -
       ACTION(REPLACE) ISOLATION(CS)
  END
/*
