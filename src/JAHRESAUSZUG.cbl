       IDENTIFICATION DIVISION.
       PROGRAM-ID. JAHRESAUSZUG.
       AUTHOR. TESTSPARKASSE-IT.
      *
      * Erstellt den Jahresabschluss-Kontoauszug. Legt die Tabellen-
      * strukturen (Monatsübersicht, Buchungspositionen) an und
      * übergibt sie an KONTOTABELLE zur Verarbeitung. Nutzt die
      * verschachtelte Copybook-Struktur KONTOAUSZUG-STRUKTUR.cpy.
      * Gerufen von: KONTOABRECHNUNG (Jahresendlauf).
      *
       DATE-WRITTEN. 2026-02-10.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY "LOG-DATA.cpy" REPLACING LK-LOG-DATA BY WS-LOG-DATA.
           COPY "KONTOAUSZUG-STRUKTUR.cpy".
           COPY "KONTO-TABELLEN.cpy".

       01  WS-KONTO-NR-PARAM            PIC X(10) VALUE "1234567890".

       PROCEDURE DIVISION.

       HAUPT-LOGIK SECTION.
       000-START.
           MOVE "INFO " TO WS-LOG-LEVEL.
           MOVE "JAHRESAUS" TO WS-LOG-SENDER.
           MOVE "JAHRESAUSZUG START" TO WS-LOG-MSG.
           CALL "LOGGER" USING WS-LOG-DATA.

           MOVE 3 TO WS-ANZAHL-POSITIONEN.

           CALL "KONTOTABELLE" USING WS-KONTO-NR-PARAM
                                     WS-MONATSUEBERSICHT
                                     WS-BUCHUNGSPOSITIONEN-STEUERUNG
                                     WS-BUCHUNGSPOSITIONEN-TAB.

           MOVE "INFO " TO WS-LOG-LEVEL.
           STRING "JAHRESAUSZUG ERSTELLT FÜR KONTO="
                  WS-KONTO-NR-PARAM INTO WS-LOG-MSG.
           CALL "LOGGER" USING WS-LOG-DATA.

           GOBACK.
