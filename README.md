# COBOL Test Repository — Testsparkasse Kernbankensystem

Dieses Repository enthält das fiktive COBOL-Batch-System der **Testsparkasse AG** (Kernbanken-Modul: Kontoabrechnung). Es dient als realitätsnahes Testprojekt für COBOL-Analysetools.

---

## Fachlicher Kontext

Das System verarbeitet monatliche Kontoabrechnungen für Giro-, Spar- und Festgeldkonten. Der nächtliche Batchlauf (`VERFAHREN`) orchestriert die Programme in der folgenden Reihenfolge:

```
VERFAHREN
  └─► MAINPROG          (Systemsteuerung + Benutzerverwaltung)
  └─► KONTOABRECHNUNG   (Monatlicher Kontoabschluss — Herzstück)
        ├─► ZINSBERECHNUNG  (Haben-/Soll-/Dispozinsen, Staffelzins)
        ├─► TRANSPROG       (Buchungsverarbeitung)
        ├─► FINPROG         (Kapitalertragsteuer, Steuerabzug)
        └─► REPORTPROG      (Kontoauszugsdruck)
  └─► DBPROG            (Datenbankoperationen)
  └─► LOGGER            (Zentrales Protokollierungssystem)
```

---

## Repository-Struktur

```
src/
  KONTOABRECHNUNG.cbl   Monatliche Kontoabrechnung — liest Konten, berechnet
                        Zinsen, verbucht Abschlüsse, druckt Kontoauszüge.
                        Enthält EXEC SQL (DB2) für Kontostand-Updates.
  ZINSBERECHNUNG.cbl    Zinsberechnung für alle Kontotypen: Habenzins-Staffel
                        (Sparkonto), Sollzins/Dispozins (Girokonto), Festzins.
  VERFAHREN.cbl         Batch-Ablaufsteuerung — orchestriert alle Schritte.
  MAINPROG.cbl          Systemsteuerung, Benutzerverwaltung.
  TRANSPROG.cbl         Buchungsverarbeitung und -validierung.
  FINPROG.cbl           Finanzberechnungen (Steuern, Abzüge).
  REPORTPROG.cbl        Kontoauszugs- und Protokollausgabe.
  FILEPROG.cbl          Sequentielle Datei-I/O (Kontenfile).
  DBPROG.cbl            Datenbankzugriff (DB2-Simulation).
  DATEPROG.cbl          Datums- und Periodenberechnungen.
  VALIDATOR.cbl         Eingabevalidierung (IBAN, Beträge, Datumsfelder).
  UTILPROG.cbl          Hilfsfunktionen.
  LOGGER.cbl            Zentrales Logging mit Level-Steuerung.
  DIALECTS.cbl          Dialekt-Kompatibilitätsschicht (OSVS/MF).

copy/
  KONTO-DATEN.cpy       Kontostruktur: Stamm, Salden, Zinsabrechnungsergebnis.
  BUCHUNGS-REC.cpy      Buchungsdatensatz inkl. Buchungsart-88-Level.
  TRANS-REC.cpy         Transaktionsdatensatz (ID, Datum, Betrag, Status).
  FIN-DATA.cpy          Finanzdaten (Betrag, Steuersatz, Abzug, Ergebnis).
  USER-DATA.cpy         Benutzerdaten (ID, Name, Rolle, Status).
  DB-RECORD.cpy         Datenbankdatensatz (Schlüssel, Felder, Status).
  LOG-DATA.cpy          Logging-Struktur (Level, Sender, Nachricht).
  CONSTANTS.cpy         Anwendungskonstanten (Version, Returncodes, FS-Werte).
  ERROR-CODES.cpy       Standardisierte Fehlercodes.
  FILE-REC.cpy          Dateideskriptor für Kontenfile.
  SYS-CONFIG.cpy        Systemkonfiguration.
  SYSTEM-INFO.cpy       Systeminformationen (Name, Umgebung).

  KONTOTABELLE.cbl      Monatsübersicht + variable Buchungspositionen
                        (OCCURS / OCCURS ... DEPENDING ON, SEARCH).
  JAHRESAUSZUG.cbl      Jahresabschluss — nutzt verschachteltes Copybook
                        KONTOAUSZUG-STRUKTUR.cpy, ruft KONTOTABELLE.
  LEGACYKONV.cbl        Altbestand-Konvertierung im GO-TO-Stil
                        (REDEFINES, PERFORM ... THRU, GO TO ... DEPENDING ON).
  DISPATCHER.cbl        Dynamischer Verteiler (CALL mit Programmname in
                        einer Variable statt Literal).
  PARTNERSCHNITTSTELLE.cbl  Referenziert absichtlich ein fehlendes
                        Copybook (PARTNER-DATEN.cpy) — testet unresolved
                        COPY.
  STAPELVERARBEITUNG.cbl    ABSICHTLICH fehlerhaft/nicht parsebar
                        (offenes String-Literal, fehlendes END-IF,
                        Merge-Konflikt-Reste) — testet das Fehlerregister.
  KONTOSTATUSPRUEFUNG.cbl   Free-Format-COBOL (>>SOURCE FORMAT FREE)
                        statt Fixed-Format — testet die Autodetektion.

copy/
  KONTO-DATEN.cpy       Kontostruktur: Stamm, Salden, Zinsabrechnungsergebnis.
  BUCHUNGS-REC.cpy      Buchungsdatensatz inkl. Buchungsart-88-Level.
  TRANS-REC.cpy         Transaktionsdatensatz (ID, Datum, Betrag, Status).
  FIN-DATA.cpy          Finanzdaten (Betrag, Steuersatz, Abzug, Ergebnis).
  USER-DATA.cpy         Benutzerdaten (ID, Name, Rolle, Status).
  DB-RECORD.cpy         Datenbankdatensatz (Schlüssel, Felder, Status).
  LOG-DATA.cpy          Logging-Struktur (Level, Sender, Nachricht).
  CONSTANTS.cpy         Anwendungskonstanten (Version, Returncodes, FS-Werte).
  ERROR-CODES.cpy       Standardisierte Fehlercodes.
  FILE-REC.cpy          Dateideskriptor für Kontenfile.
  SYS-CONFIG.cpy        Systemkonfiguration.
  SYSTEM-INFO.cpy       Systeminformationen (Name, Umgebung).
  KONTO-TABELLEN.cpy    Monatsübersicht (OCCURS) + Buchungspositionen
                        (OCCURS ... DEPENDING ON); bindet ERROR-CODES.cpy
                        verschachtelt ein.
  LEGACY-SATZ.cpy       Altdatensatz mit satzartabhängigem REDEFINES.
  KONTOAUSZUG-STRUKTUR.cpy  Bindet KONTO-DATEN.cpy, BUCHUNGS-REC.cpy und
                        USER-DATA.cpy per COPY ein (verschachteltes COPY).

data/
  users.dat             Testdaten: Benutzerdatei im Fixformat.

jcl/
  ABRECHNUNGSLAUF.jcl   Batch-Job, der VERFAHREN startet und über ein PROC
                        einen Reporting-Folgeschritt anstößt — testet die
                        gemischte COBOL+JCL-Ingestion.
  KONTOAUSZPR.proc      Wiederverwendbares PROC für den Reporting-Schritt.

scripts/
  compile.sh            GnuCOBOL-Kompilierung aller Programme.
  run.sh                Testlauf-Script.
```

---

## Technische Merkmale

- **EXEC SQL / DB2**: `KONTOABRECHNUNG.cbl` enthält eingebettetes SQL (SELECT, UPDATE, Cursor) für den Datenbankzugriff — typisch für Mainframe-COBOL-Systeme.
- **Copybooks**: Alle Datenstrukturen sind in `copy/` ausgelagert und werden per `COPY`-Statement mit optionalem `REPLACING` eingebunden.
- **COMP-3 (Packed Decimal)**: Geldbeträge und Salden werden als `PIC S9(09)V99 COMP-3` gespeichert (IBM-Mainframe-Standard).
- **88-Level Condition Names**: Statusfelder (Kontostatus, Buchungsart, Zinsstatus) verwenden `88`-Level für lesbaren Code.
- **Interprogram-Communication**: Programme rufen sich gegenseitig via `CALL ... USING` auf und übergeben Datenstrukturen aus den Copybooks.
- **Zinsstaffel**: `ZINSBERECHNUNG.cbl` implementiert eine dreistufige Zinsstaffel für Sparkonten (bis 5.000 €, bis 25.000 €, darüber).
- **OCCURS / OCCURS DEPENDING ON**: `KONTOTABELLE.cbl` verwaltet eine feste 12-Monats-Tabelle sowie eine variable Buchungspositionen-Tabelle (0–50 Einträge), inklusive `SEARCH` auf einer indizierten Tabelle.
- **REDEFINES**: `LEGACYKONV.cbl` interpretiert ein Altsystem-Rohfeld je nach Satzart als Betrag oder Datum um.
- **Dynamischer CALL**: `DISPATCHER.cbl` ruft sein Zielprogramm über eine zur Laufzeit befüllte Variable auf statt über ein Literal — zur Compile-Zeit nicht auflösbar.
- **PERFORM ... THRU / GO TO ... DEPENDING ON**: `LEGACYKONV.cbl` ist bewusst im alten GO-TO-Stil geschrieben, wie er in gewachsenen Migrationsprogrammen vorkommt.
- **Unresolved COPY**: `PARTNERSCHNITTSTELLE.cbl` bindet ein Copybook ein, das nicht im Repository liegt (simuliert eine externe, nicht mitgelieferte Copybook-Bibliothek).
- **Absichtlich fehlerhaftes Programm**: `STAPELVERARBEITUNG.cbl` ist nicht vollständig parsebar (offenes String-Literal, fehlendes `END-IF`, Merge-Konflikt-Reste) und testet die Fehlerregister-Behandlung beim Repository-Sync.
- **JCL**: `jcl/ABRECHNUNGSLAUF.jcl` + `jcl/KONTOAUSZPR.proc` bilden einen Batch-Job mit PROC-Aufruf ab, der `VERFAHREN` und `REPORTPROG` startet.
- **Free-Format-COBOL**: `KONTOSTATUSPRUEFUNG.cbl` ist im Free-Format (`>>SOURCE FORMAT FREE`, `*>`-Kommentare) geschrieben statt im sonst durchgängig genutzten Fixed-Format.
- **Verschachteltes COPY**: `copy/KONTOAUSZUG-STRUKTUR.cpy` und `copy/KONTO-TABELLEN.cpy` binden selbst weitere Copybooks per `COPY` ein — testet rekursive Copybook-Auflösung.
