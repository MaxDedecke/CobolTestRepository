//ABRLAUF  JOB (ACCT123),'TESTSPARKASSE BATCH',
//         CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//         NOTIFY=&SYSUID
//*
//* ABRECHNUNGSLAUF - naechtlicher Batchjob fuer die monatliche
//* Kontoabrechnung. Startet VERFAHREN, das MAINPROG,
//* KONTOABRECHNUNG, DBPROG und LOGGER orchestriert (siehe
//* README.md). Gemischte COBOL+JCL-Ingestion: bildet ab, wie ein
//* Batch-Job reale COBOL-Programme im Kernbankensystem aufruft.
//*
//JOBLIB   DD DSN=TSPK.KERNBANK.LOADLIB,DISP=SHR
//*
//STEP010  EXEC PGM=VERFAHREN
//STEPLIB  DD DSN=TSPK.KERNBANK.LOADLIB,DISP=SHR
//KONTOIN  DD DSN=TSPK.KONTEN.BESTAND(+0),DISP=SHR
//AUSZUG   DD DSN=TSPK.KONTOAUSZUEGE.PRINT,
//         DISP=(NEW,CATLG,DELETE),
//         SPACE=(CYL,(10,5),RLSE),
//         DCB=(RECFM=FB,LRECL=133,BLKSIZE=13300)
//SYSOUT   DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//*
//* Folgeschritt nur bei Returncode < 4 aus STEP010 - typische
//* Batchketten-Abhaengigkeit vor dem DB-Reorg-Schritt.
//*
//STEP020  EXEC PGM=DBPROG,COND=(4,LT,STEP010)
//STEPLIB  DD DSN=TSPK.KERNBANK.LOADLIB,DISP=SHR
//SYSOUT   DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//*
//* Reporting-Schritt ueber ein PROC (ausgelagerte, wiederver-
//* wendbare Verfahrensschritt-Definition).
//*
//STEP030  EXEC PROC=KONTOAUSZPR,MONAT=&MONAT
//
