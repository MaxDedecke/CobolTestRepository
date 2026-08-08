      *****************************************************************
      * COPYBOOK: LEGACY-SATZ
      * Altdatensatz aus dem Vorgängersystem (vor Umstellung auf
      * KONTO-DATEN.cpy). Ein Rohfeld wird je nach Satzart
      * unterschiedlich interpretiert: als numerischer Betrag oder
      * als Datumsfeld (TTMMJJJJ). Klassisches REDEFINES-Muster für
      * satzartabhängige Feldinterpretation in Altbeständen.
      *****************************************************************
       01  LEGACY-KONTOSATZ.
           05  LEGACY-SATZART        PIC X(01).
               88  LEGACY-SATZ-BETRAG    VALUE "B".
               88  LEGACY-SATZ-DATUM     VALUE "D".
               88  LEGACY-SATZ-TEXT      VALUE "T".
           05  LEGACY-KONTO-NR       PIC X(10).
           05  LEGACY-ROHFELD        PIC X(10).
           05  LEGACY-ROHFELD-BETRAG REDEFINES LEGACY-ROHFELD.
               10  LR-BETRAG-VORZEICHEN PIC X(01).
               10  LR-BETRAG-WERT       PIC 9(07)V99.
           05  LEGACY-ROHFELD-DATUM  REDEFINES LEGACY-ROHFELD.
               10  LR-DATUM-TAG          PIC 9(02).
               10  LR-DATUM-MONAT        PIC 9(02).
               10  LR-DATUM-JAHR         PIC 9(04).
               10  FILLER                PIC X(02).
           05  LEGACY-VERARBEITUNGS-KZ PIC 9(01).
               88  LEGACY-KZ-NEU            VALUE 0.
               88  LEGACY-KZ-KONVERTIERT    VALUE 1.
               88  LEGACY-KZ-FEHLER         VALUE 9.
