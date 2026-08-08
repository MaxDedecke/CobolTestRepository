      >>SOURCE FORMAT FREE
      *> ================================================================
      *> PROGRAM-ID: KONTOSTATUSPRUEFUNG
      *> Freiformat-COBOL (Free-Format Source) - moderne Schreibweise
      *> ohne Spaltenbindung, wie sie z.B. aus COBOL-IDEs oder bei der
      *> Migration aus anderen Systemen entsteht. Testet die
      *> automatische Fixed/Free-Format-Erkennung an einem gemischten
      *> Repository (F-021).
      *> ================================================================

      IDENTIFICATION DIVISION.
      PROGRAM-ID. KONTOSTATUSPRUEFUNG.
      AUTHOR. TESTSPARKASSE-IT.

      DATA DIVISION.
      WORKING-STORAGE SECTION.
      COPY "LOG-DATA.cpy" REPLACING LK-LOG-DATA BY WS-LOG-DATA.

      01 WS-PRUEF-FELDER.
         05 WS-KONTO-NR PIC X(10).
         05 WS-STATUS-CODE PIC X(01) VALUE "A".
            88 STATUS-AKTIV VALUE "A".
            88 STATUS-GESPERRT VALUE "G".
            88 STATUS-AUFGELOEST VALUE "X".
         05 WS-PRUEFERGEBNIS PIC X(20).

      PROCEDURE DIVISION.

      000-START.
      *> Kurzer Statuscheck ohne Spaltenzwang - Kommentare per *>
      *> statt Sternchen in Spalte 7.
          MOVE "INFO " TO WS-LOG-LEVEL
          MOVE "KSTATUS" TO WS-LOG-SENDER
          MOVE "KONTOSTATUSPRUEFUNG START" TO WS-LOG-MSG
          CALL "LOGGER" USING WS-LOG-DATA

          EVALUATE TRUE
             WHEN STATUS-AKTIV
                MOVE "KONTO IST AKTIV" TO WS-PRUEFERGEBNIS
             WHEN STATUS-GESPERRT
                MOVE "KONTO IST GESPERRT" TO WS-PRUEFERGEBNIS
             WHEN STATUS-AUFGELOEST
                MOVE "KONTO IST AUFGELOEST" TO WS-PRUEFERGEBNIS
             WHEN OTHER
                MOVE "STATUS UNBEKANNT" TO WS-PRUEFERGEBNIS
          END-EVALUATE

          DISPLAY "PRUEFERGEBNIS: " WS-PRUEFERGEBNIS

          GOBACK.
