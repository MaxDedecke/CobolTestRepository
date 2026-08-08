      *****************************************************************
      * COPYBOOK: KONTOAUSZUG-STRUKTUR
      * Gesamtstruktur für die Jahresauszugserstellung. Bindet die
      * Basisdatenstrukturen für Konto, Buchung und Sachbearbeiter per
      * COPY ein. Verschachteltes COPY: dieses Copybook enthält selbst
      * weitere COPY-Anweisungen, die rekursiv aufgelöst werden müssen.
      *****************************************************************
           COPY "KONTO-DATEN.cpy".
           COPY "BUCHUNGS-REC.cpy".
           COPY "USER-DATA.cpy"
                REPLACING USER-RECORD BY WS-SACHBEARBEITER.
