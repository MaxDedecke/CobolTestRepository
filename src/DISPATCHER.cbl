       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPATCHER.
       AUTHOR. TESTSPARKASSE-IT.
      *
      * Dynamischer Verteiler für Buchungsfolgeprogramme. Das
      * Zielprogramm wird zur Laufzeit anhand des Buchungstyps
      * ermittelt und per dynamischem CALL (Programmname in einer
      * Variable statt als Literal) aufgerufen - zur Compile-Zeit
      * nicht statisch auflösbar.
      *
       DATE-WRITTEN. 2026-02-10.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY "LOG-DATA.cpy" REPLACING LK-LOG-DATA BY WS-LOG-DATA.
           COPY "DB-RECORD.cpy" REPLACING DB-RECORD BY WS-DB-REC.

       01  WS-VERTEILER-FELDER.
           05  WS-PROGRAMM-NAME         PIC X(10).
           05  WS-BUCHUNGSTYP           PIC X(02).

       LINKAGE SECTION.
       01  LK-BUCHUNGSTYP               PIC X(02).

       PROCEDURE DIVISION USING LK-BUCHUNGSTYP.

       HAUPT-LOGIK SECTION.
       000-START.
           MOVE LK-BUCHUNGSTYP TO WS-BUCHUNGSTYP.
           PERFORM 100-ZIELPROGRAMM-ERMITTELN.

           IF WS-PROGRAMM-NAME NOT = SPACES
               MOVE "INFO " TO WS-LOG-LEVEL
               STRING "DYNAMISCHER AUFRUF ZIEL=" WS-PROGRAMM-NAME
                      INTO WS-LOG-MSG
               CALL "LOGGER" USING WS-LOG-DATA

      *        Dynamischer CALL: Programmname steht zur Laufzeit in
      *        WS-PROGRAMM-NAME, nicht als Literal im Quelltext.
               CALL WS-PROGRAMM-NAME USING WS-DB-REC
           ELSE
               MOVE "ERROR" TO WS-LOG-LEVEL
               STRING "KEIN ZIELPROGRAMM FÜR TYP=" WS-BUCHUNGSTYP
                      INTO WS-LOG-MSG
               CALL "LOGGER" USING WS-LOG-DATA
           END-IF.

           GOBACK.

       VERTEILUNG SECTION.
       100-ZIELPROGRAMM-ERMITTELN.
           EVALUATE WS-BUCHUNGSTYP
               WHEN "GS"
                   MOVE "TRANSPROG" TO WS-PROGRAMM-NAME
               WHEN "ZG"
                   MOVE "TRANSPROG" TO WS-PROGRAMM-NAME
               WHEN "DB"
                   MOVE "DBPROG" TO WS-PROGRAMM-NAME
               WHEN "RP"
                   MOVE "REPORTPROG" TO WS-PROGRAMM-NAME
               WHEN OTHER
                   MOVE SPACES TO WS-PROGRAMM-NAME
           END-EVALUATE.
