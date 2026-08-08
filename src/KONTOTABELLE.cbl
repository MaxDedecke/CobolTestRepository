       IDENTIFICATION DIVISION.
       PROGRAM-ID. KONTOTABELLE.
       AUTHOR. TESTSPARKASSE-IT.
      *
      * Verwaltet die Monatsübersicht und variable Buchungspositionen
      * eines Kontos für den Jahresabschluss. Demonstriert OCCURS
      * (feste 12er-Tabelle) und OCCURS ... DEPENDING ON (variable
      * Buchungspositionen-Tabelle) sowie SEARCH auf einer indizierten
      * Tabelle. Gerufen von: JAHRESAUSZUG.
      *
       DATE-WRITTEN. 2026-02-10.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY "LOG-DATA.cpy" REPLACING LK-LOG-DATA BY WS-LOG-DATA.

       01  WS-ARBEITSFELDER.
           05  WS-JAHRESSUMME          PIC S9(11)V99 COMP-3 VALUE 0.
           05  WS-GESUCHTER-MONAT      PIC 9(02).
           05  WS-SUCH-ERGEBNIS        PIC X(01) VALUE "N".
               88  MONAT-GEFUNDEN          VALUE "J".
           05  WS-TABELLEN-STATUS      PIC 9(02) VALUE 0.

       LINKAGE SECTION.
       01  LK-KONTO-NR                 PIC X(10).
           COPY "KONTO-TABELLEN.cpy".

       PROCEDURE DIVISION USING LK-KONTO-NR
                                WS-MONATSUEBERSICHT
                                WS-BUCHUNGSPOSITIONEN-STEUERUNG
                                WS-BUCHUNGSPOSITIONEN-TAB.

       HAUPT-LOGIK SECTION.
       000-START.
           MOVE "INFO " TO WS-LOG-LEVEL.
           MOVE "KONTOTAB" TO WS-LOG-SENDER.
           STRING "KONTOTABELLE START KONTO=" LK-KONTO-NR
                  INTO WS-LOG-MSG.
           CALL "LOGGER" USING WS-LOG-DATA.

           PERFORM 100-MONATSUEBERSICHT-AUFBAUEN.
           PERFORM 200-BUCHUNGSPOSITIONEN-PRÜFEN.
           PERFORM 300-JAHRESSUMME-ERMITTELN.

           MOVE 6 TO WS-GESUCHTER-MONAT.
           PERFORM 400-MONAT-SUCHEN.

           GOBACK.

       TABELLENAUFBAU SECTION.
       100-MONATSUEBERSICHT-AUFBAUEN.
           PERFORM VARYING MONAT-IDX FROM 1 BY 1
                   UNTIL MONAT-IDX > 12
               MOVE MONAT-IDX TO MS-MONAT-NR (MONAT-IDX)
               MOVE 0 TO MS-SALDO-ENDE (MONAT-IDX)
               MOVE 0 TO MS-ZINSEN-GUTGESCHRIEBEN (MONAT-IDX)
               MOVE "N" TO MS-ABGESCHLOSSEN (MONAT-IDX)
           END-PERFORM.

       200-BUCHUNGSPOSITIONEN-PRÜFEN.
           MOVE ERR-SUCCESS OF WS-TAB-ERR-CODES TO WS-TABELLEN-STATUS.
           IF WS-ANZAHL-POSITIONEN > 0
               PERFORM VARYING POSITION-IDX FROM 1 BY 1
                       UNTIL POSITION-IDX > WS-ANZAHL-POSITIONEN
                   IF BP-BETRAG (POSITION-IDX) = 0
                       MOVE ERR-INVALID-INPUT OF WS-TAB-ERR-CODES
                            TO WS-TABELLEN-STATUS
                       MOVE "WARN " TO WS-LOG-LEVEL
                       STRING "BUCHUNGSPOSITION OHNE BETRAG LFD="
                              BP-LFD-NR (POSITION-IDX)
                              INTO WS-LOG-MSG
                       CALL "LOGGER" USING WS-LOG-DATA
                   END-IF
               END-PERFORM
           ELSE
               MOVE ERR-NOT-FOUND OF WS-TAB-ERR-CODES
                    TO WS-TABELLEN-STATUS
               MOVE "INFO " TO WS-LOG-LEVEL
               MOVE "KEINE BUCHUNGSPOSITIONEN VORHANDEN" TO WS-LOG-MSG
               CALL "LOGGER" USING WS-LOG-DATA
           END-IF.

       AUSWERTUNG SECTION.
       300-JAHRESSUMME-ERMITTELN.
           MOVE 0 TO WS-JAHRESSUMME.
           PERFORM VARYING MONAT-IDX FROM 1 BY 1
                   UNTIL MONAT-IDX > 12
               ADD MS-SALDO-ENDE (MONAT-IDX) TO WS-JAHRESSUMME
           END-PERFORM.

       400-MONAT-SUCHEN.
           SET MONAT-IDX TO 1.
           SEARCH WS-MONATSSALDO
               AT END
                   MOVE "N" TO WS-SUCH-ERGEBNIS
               WHEN MS-MONAT-NR (MONAT-IDX) = WS-GESUCHTER-MONAT
                   MOVE "J" TO WS-SUCH-ERGEBNIS
           END-SEARCH.

           IF MONAT-GEFUNDEN
               MOVE "INFO " TO WS-LOG-LEVEL
               MOVE "GESUCHTER MONAT GEFUNDEN" TO WS-LOG-MSG
           ELSE
               MOVE "WARN " TO WS-LOG-LEVEL
               MOVE "GESUCHTER MONAT NICHT GEFUNDEN" TO WS-LOG-MSG
           END-IF.
           CALL "LOGGER" USING WS-LOG-DATA.
