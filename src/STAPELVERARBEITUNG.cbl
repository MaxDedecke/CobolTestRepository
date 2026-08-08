       IDENTIFICATION DIVISION.
       PROGRAM-ID. STAPELVERARBEITUNG.
       AUTHOR. TESTSPARKASSE-IT.
      *
      * ACHTUNG: Dieses Programm ist ABSICHTLICH fehlerhaft und nicht
      * vollständig parsebar. Es simuliert einen unsauberen Checkin
      * (Merge-Konflikt-Reste, unvollständig gespeicherte Datei) und
      * testet, dass der Repository-Sync das Programm im Fehler-
      * register erfasst statt den gesamten Ingestion-Lauf
      * abzubrechen (siehe F-029).
      *
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-STAPEL-DATEN.
           05  WS-STAPEL-ID          PIC X(10).
           05  WS-STAPEL-BETRAG      PIC S9(07)V99 COMP-3.
           05  WS-MELDUNGSTEXT       PIC X(40) VALUE "UNVOLLSTÄNDIGER STRING-LITERAL

       PROCEDURE DIVISION.

       000-START.
           DISPLAY "STAPELVERARBEITUNG START"
           IF WS-STAPEL-BETRAG > 0
               MOVE "POSITIV" TO WS-MELDUNGSTEXT
           ELSE
               MOVE "NEGATIV" TO WS-MELDUNGSTEXT

      * Absichtlich fehlendes END-IF und fehlender Satzendepunkt
      * oberhalb - die Datensatzstruktur ist außerdem durch das
      * offene String-Literal in WS-MELDUNGSTEXT nicht mehr gültig.

      <<<<<<< HEAD
           CALL "LOGGER" USING WS-STAPEL-DATEN
      =======
           CALL "LOGGER" USING WS-STAPEL-ID
      >>>>>>> feature/stapel-fix

           GOBACK.
