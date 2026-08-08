       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARTNERSCHNITTSTELLE.
       AUTHOR. TESTSPARKASSE-IT.
      *
      * Schnittstelle zur Verarbeitung eingehender Meldungen der
      * Partnerbank (Zwischenbanken-Clearing). Die Datensatzstruktur
      * PARTNER-DATEN stammt aus der zentralen Copybook-Bibliothek
      * des Clearing-Systems, die in einem separaten Repository
      * gepflegt wird und HIER ABSICHTLICH NICHT VORHANDEN ist -
      * testet die unresolved-COPY-Behandlung des Repository-Syncs.
      *
       DATE-WRITTEN. 2026-02-10.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY "LOG-DATA.cpy" REPLACING LK-LOG-DATA BY WS-LOG-DATA.

      *    Copybook liegt in der zentralen Clearing-Copybook-
      *    Bibliothek (separates Monorepo, hier nicht eingebunden).
           COPY "PARTNER-DATEN.cpy".

       01  WS-VERARBEITUNGSSTATUS       PIC X(02) VALUE "00".

       PROCEDURE DIVISION.

       HAUPT-LOGIK SECTION.
       000-START.
           MOVE "INFO " TO WS-LOG-LEVEL.
           MOVE "PARTNERIF" TO WS-LOG-SENDER.
           MOVE "PARTNERSCHNITTSTELLE START" TO WS-LOG-MSG.
           CALL "LOGGER" USING WS-LOG-DATA.

           PERFORM 100-PARTNERSATZ-PRÜFEN.

           MOVE "INFO " TO WS-LOG-LEVEL.
           MOVE "PARTNERSCHNITTSTELLE BEENDET" TO WS-LOG-MSG.
           CALL "LOGGER" USING WS-LOG-DATA.
           GOBACK.

       100-PARTNERSATZ-PRÜFEN.
           IF PARTNER-KONTO-NR = SPACES
               MOVE "02" TO WS-VERARBEITUNGSSTATUS
           ELSE
               MOVE "00" TO WS-VERARBEITUNGSSTATUS
           END-IF.
