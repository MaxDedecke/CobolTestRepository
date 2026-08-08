      *****************************************************************
      * COPYBOOK: KONTO-TABELLEN
      * Tabellenstrukturen für Monatsübersicht und variable Buchungs-
      * positionen eines Kontos. Deckt OCCURS (feste Tabelle) und
      * OCCURS ... DEPENDING ON (variable Tabelle) ab.
      *****************************************************************

      *****************************************************************
      * SECTION: MONATSUEBERSICHT (feste Tabelle, 12 Monate)
      *****************************************************************
       01  WS-MONATSUEBERSICHT.
           05  WS-MONATSSALDO OCCURS 12 TIMES
                               INDEXED BY MONAT-IDX.
               10  MS-MONAT-NR              PIC 9(02).
               10  MS-SALDO-ENDE            PIC S9(09)V99 COMP-3.
               10  MS-ZINSEN-GUTGESCHRIEBEN PIC S9(07)V99 COMP-3.
               10  MS-ABGESCHLOSSEN         PIC X(01).
                   88  MS-MONAT-OK              VALUE "J".
                   88  MS-MONAT-OFFEN           VALUE "N".

      *****************************************************************
      * SECTION: BUCHUNGSPOSITIONEN (variable Tabelle)
      * Anzahl schwankt je Konto zwischen 0 und 50 Positionen pro
      * Abrechnungszeitraum - klassischer Fall für OCCURS DEPENDING ON.
      * Bindet ERROR-CODES.cpy für die Tabellenvalidierung ein
      * (verschachteltes COPY: dieses Copybook enthält selbst eine
      * COPY-Anweisung).
      *****************************************************************
       01  WS-BUCHUNGSPOSITIONEN-STEUERUNG.
           05  WS-ANZAHL-POSITIONEN     PIC 9(03) VALUE 0.
           COPY "ERROR-CODES.cpy"
                REPLACING ERR-CODES BY WS-TAB-ERR-CODES.

       01  WS-BUCHUNGSPOSITIONEN-TAB.
           05  WS-BUCHUNGSPOSITION OCCURS 1 TO 50 TIMES
                               DEPENDING ON WS-ANZAHL-POSITIONEN
                               INDEXED BY POSITION-IDX.
               10  BP-LFD-NR            PIC 9(03).
               10  BP-BUCHUNGSTAG       PIC 9(08).
               10  BP-BETRAG            PIC S9(07)V99 COMP-3.
               10  BP-BUCHUNGSTEXT      PIC X(30).
