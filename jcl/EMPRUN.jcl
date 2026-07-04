//STUD01C  JOB (ACCT),'RUN EMPMAINT',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID
//*--------------------------------------------------------------
//* EMPRUN - runs EMPMAINT under DB2 using the plan built
//*          in EMPBIND. SYSTSIN has the ACCEPT input the
//*          program reads (menu choice + field values).
//*--------------------------------------------------------------
//GO       EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD DSN=STUD01.LOAD.LIB,DISP=SHR
//         DD DSN=DSN910.SDSNLOAD,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSOUT   DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DSN1)
  RUN PROGRAM(EMPMAINT) PLAN(STUD01PL) -
      LIB('STUD01.LOAD.LIB')
  END
/*
//SYSIN    DD *
2
IT01
4
/*
