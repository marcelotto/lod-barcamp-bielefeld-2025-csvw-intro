---
marp: true
theme: default
class: lead
paginate: true
footer: LOD Barcamp Bielefeld 2025
style:
---

<!-- _class: lead -->
<!-- _footer: "" -->
<!-- _paginate: false -->

# CSV on the Web (CSVW)
## Von tabellarischen Daten zu Linked Open Data

**LOD Barcamp Bielefeld**

Marcel Otto

---

# Von 3★ zu 5★

![5-Sterne Open Data Schema](images/Tim_Berners-Lee_5-star_Open_Data_plan.png)

---

# Die Probleme von CSV

- ❌ Keine Typen (ist "42" Text oder Zahl?)
- ❌ Keine Einheiten (Meter? Euro? Prozent?)
- ❌ Codes ohne Erklärung (Was bedeutet `geschlecht=1`?)
- ❌ Keine direkten Beziehungen zwischen Tabellen
- ❌ Fehlende Provenienz (Quelle, Lizenz, Ersteller?)

---

# Die Lösung: CSV on the Web (CSVW)

**W3C Standard seit Dezember 2015**

Seit 2020 offizielle Empfehlung der Government Digital Service Einheit der Regierung von Großbritannien:

> Use the CSV on the Web (CSVW) standard to add metadata to describe the contents and structure of comma-separated values (CSV) data files.
>
> — [GDS Recommended Open Standards for Government](https://www.gov.uk/government/publications/recommended-open-standards-for-government/using-metadata-to-describe-csv-data)

---

# Kernprinzipien von CSVW

```mermaid
graph LR
    A[CSV-Datei<br/>unverändert] --> C{Transformation}
    B[JSON-LD<br/>Metadaten] --> C
    C --> D[RDF]
    C --> E[JSON]

    style A fill:#f9f,stroke:#333,stroke-width:2px
    style B fill:#bbf,stroke:#333,stroke-width:2px
    style C fill:#bfb,stroke:#333,stroke-width:2px
    style D fill:#fdb,stroke:#333,stroke-width:2px
    style E fill:#fdb,stroke:#333,stroke-width:2px
```

1. **Zero-Edit-Prinzip** – CSV bleibt unverändert
2. **Deklarative Metadaten** – JSON-LD beschreibt Struktur & Semantik
3. **Standardisierte Transformation** – Definierte Algorithmen für RDF/JSON

---

# Unser Beispiel: Bielefelder Bevölkerungsdaten

**Bevölkerungsstruktur Bielefeld 2000-2019**

```csv
stichtag;stad_name;stad_id_k;stat_name;stat_id;stat_id_k;geschlecht;altersgruppen4;einwohnerzahl
31122000;Mitte;0;Alt- und Neustadt;05711000001;01;1;1;147
31122000;Mitte;0;Alt- und Neustadt;05711000001;01;1;2;1050
31122000;Mitte;0;Alt- und Neustadt;05711000001;01;1;3;106
...
```

Quelle: [Open Data Bielefeld](https://open-data.bielefeld.de/)

---

# Metadaten von der Open Data Plattform

```csv
Spalte;Typ;Beschreibung
stichtag;numerisch;TTMMJJJJ

stad_name;Zeichenfolge;Name der Stadtbezirke
stad_id_k;numerisch;Kurz-ID der Stadtbezirke

stat_name;Zeichenfolge;Name der Statistischen Bezirke
stat_id;Zeichenfolge;ID der Statistischen Bezirke
stat_id_k;Zeichenfolge;Kurz-ID der Statistischen Bezirke

geschlecht;numerisch;"Geschlecht (1 : männlich; 2: weiblich; 3: gesamt)"
altersgruppen4;numerisch;"Altersgruppen in Jahren (1: unter 18 Jahre; 2: 18 bis unter 65 Jahre; 3: 65 bis unter 80; 4: 80 Jahre und älter)"
einwohnerzahl;numerisch;Einwohnerzahl
;;
Der Quellenvermerk ist bei jeder Nutzung erforderlich und in diesem Fall wie folgt auszugestalten:;;
© Stadt Bielefeld, Presseamt/Statistikstelle (CC BY-SA 4.0);;
```

---

<!-- _class: lead -->

# Schritt 1: Grundgerüst

---

# `@context` und `url`

```json
{
  "@context": "http://www.w3.org/ns/csvw",
  "url": "bielefeld_bev_struktur_2000bis2019.csv"
}
```

Dateiname: `bielefeld_bev_struktur_2000bis2019.csv-metadata.json`

---

# `dialect`

```json
{
  ...
  "dialect": {
    "delimiter": ";",
    "encoding": "utf-8",
    "header": true
  }
}
```

---

# Dublin Core Metadaten

```json
{
  "@context": "http://www.w3.org/ns/csvw",
  "url": "bielefeld_bev_struktur_2000bis2019.csv",
  "dc:title": "Bevölkerungsstruktur Stadt Bielefeld 2000-2019",
  "dc:description": "Einwohnerzahl nach Bezirken, Geschlecht und Altersgruppen",
  "dc:license": {"@id": "https://creativecommons.org/licenses/by-sa/4.0/"},
  "dc:publisher": {
    "@type": "schema:Organization",
    "schema:name": "Stadt Bielefeld, Presseamt/Statistikstelle",
    "schema:url": "https://service.bielefeld.de/detail/-/vr-bis-detail/einrichtung/534651/show"
  },
  "dialect": {"delimiter": ";", "encoding": "utf-8", "header": true}
}
```

---

<!-- _class: lead -->

# Schritt 2: Spalten beschreiben

---

# `tableSchema` mit `columns`

```json
{
  "@context": "http://www.w3.org/ns/csvw",
  "url": "bielefeld_bev_struktur_2000bis2019.csv",
  "tableSchema": {
    "columns": [
      {"titles": "stichtag"},
      {"titles": "stad_name", "dc:description": "Name der Stadtbezirke"},
      {"titles": "stad_id_k"},
      {"titles": "stat_name", "dc:description": "Name der Statistischen Bezirke"},
      {"titles": "stat_id"},
      {"titles": "stat_id_k"},
      {"titles": "geschlecht"},
      {"titles": "altersgruppen4", "name": "altersgruppe"},
      {"titles": "einwohnerzahl"}
    ]
  }
  ...
```

---

<!-- _class: lead -->

# Schritt 3: Datentypen

---

# `datatype` Basics

```json
{
  "titles": "stad_name",
  "datatype": "string"
}
```

```json
{
  "titles": "einwohnerzahl",
  "datatype": "integer"
}
```

---

# `datatype` Constraints mit `format`

```json
{
  "titles": "stichtag",
  "datatype": {
    "base": "date",
    "format": "ddMMyyyy"
  }
}
```

`31122000` → `2000-12-31`

---

# `datatype` Constraints mit `format`

```json
{
  "titles": "geschlecht",
  "dc:description": "1: männlich, 2: weiblich, 3: gesamt",
  "datatype": {"base": "integer", "minimum": 1, "maximum": 3}
}
```

```json
{
  "titles": "altersgruppen4",
  "dc:description": "1: unter 18, 2: 18-64, 3: 65-79, 4: 80+",
  "datatype": {"base": "integer", "minimum": 1, "maximum": 4}
}
```

---

# Zwischenergebnis: Spalten mit Datentypen

```json
"columns": [
  {"titles": "stichtag",
   "datatype": {"base": "date", "format": "ddMMyyyy"}},
  {"titles": "stad_name",      "datatype": "string"},
  {"titles": "stad_id_k",      "datatype": "string"},
  {"titles": "stat_name",      "datatype": "string"},
  {"titles": "stat_id",        "datatype": "string"},
  {"titles": "stat_id_k",      "datatype": "string"},
  {"titles": "geschlecht",
   "datatype": {"base": "integer", "minimum": 1, "maximum": 3}},
  {"titles": "altersgruppen4", "name": "altersgruppe",
   "datatype": {"base": "integer", "minimum": 1, "maximum": 4}},
  {"titles": "einwohnerzahl",  "datatype": "integer"}
]
```

---

<!-- _class: lead -->

# Schritt 4: URI-Mapping

---

# `aboutUrl`

```json
{
  "tableSchema": {
    "aboutUrl": "http://data.bielefeld.de/population/{stat_id}/{stichtag}/{geschlecht}/{altersgruppen4}",
    "columns": [...]
  }
}
```

Jede Zeile bekommt eine eindeutige URI als Subjekt.

Beispiel: `http://data.bielefeld.de/population/05711000001/31122000/1/1`

---

# `propertyUrl`

```json
{
  "titles": "stichtag",
  "datatype": {"base": "date", "format": "ddMMyyyy"},
  "propertyUrl": "http://purl.org/linked-data/sdmx/2009/dimension#refPeriod"
}
```

```json
{
  "titles": "einwohnerzahl",
  "datatype": "integer",
  "propertyUrl": "http://purl.org/linked-data/sdmx/2009/measure#obsValue"
}
```

---

# `valueUrl`

```json
{
  "titles": "geschlecht",
  "datatype": {"base": "integer", "minimum": 1, "maximum": 3},
  "propertyUrl": "http://purl.org/linked-data/sdmx/2009/dimension#sex",
  "valueUrl": "http://data.bielefeld.de/code/sex/{geschlecht}"
}
```

`geschlecht = 1` → `<http://data.bielefeld.de/code/sex/1>`

---

# `virtual` Spalten

```json
{
  "virtual": true,
  "propertyUrl": "rdf:type",
  "valueUrl": "http://purl.org/linked-data/cube#Observation"
}
```

Erzeugt für jede Zeile: `<subject> rdf:type qb:Observation`

---

# `suppressOutput`

```json
{
  "titles": "stad_name",
  "datatype": "string",
  "suppressOutput": true
}
```

Spalte wird bei der RDF-Transformation ignoriert.

---

# Finales Metadaten-Dokument

```json
{
  "@context": "http://www.w3.org/ns/csvw",
  "url": "bielefeld_bev_struktur_2000bis2019.csv",
  "dc:title": "Bevölkerungsstruktur Stadt Bielefeld 2000-2019",
  "dc:license": {"@id": "https://creativecommons.org/licenses/by-sa/4.0/"},
  "dialect": {"delimiter": ";", "encoding": "utf-8", "header": true},
  "tableSchema": {
    "aboutUrl": "http://data.bielefeld.de/population/{stat_id}/{stichtag}/{geschlecht}/{altersgruppen4}",
    "columns": [
      {"titles": "stichtag", "datatype": {"base": "date", "format": "ddMMyyyy"},
       "propertyUrl": "http://purl.org/linked-data/sdmx/2009/dimension#refPeriod"},
      {"titles": "stad_name", "suppressOutput": true},
      {"titles": "stad_id_k", "suppressOutput": true},
      {"titles": "stat_name", "suppressOutput": true},
      {"titles": "stat_id", "propertyUrl": "http://purl.org/linked-data/sdmx/2009/dimension#refArea",
       "valueUrl": "http://data.bielefeld.de/area/{stat_id}"},
      {"titles": "stat_id_k", "suppressOutput": true},
      {"titles": "geschlecht", "datatype": {"base": "integer", "minimum": 1, "maximum": 3},
       "propertyUrl": "http://purl.org/linked-data/sdmx/2009/dimension#sex",
       "valueUrl": "http://data.bielefeld.de/code/sex/{geschlecht}"},
      {"titles": "altersgruppen4", "datatype": {"base": "integer", "minimum": 1, "maximum": 4},
       "propertyUrl": "http://data.bielefeld.de/dimension/ageGroup",
       "valueUrl": "http://data.bielefeld.de/code/ageGroup/{altersgruppen4}"},
      {"titles": "einwohnerzahl", "datatype": "integer",
       "propertyUrl": "http://purl.org/linked-data/sdmx/2009/measure#obsValue"},
      {"virtual": true, "propertyUrl": "rdf:type",
       "valueUrl": "http://purl.org/linked-data/cube#Observation"}
    ]
  }
}
```

---

# Von CSV zu RDF

**Eine Zeile aus unserer CSV:**
```csv
31122000;Mitte;0;Alt- und Neustadt;05711000001;01;1;1;147
```

**Generierte RDF-Triples (Turtle):**
```turtle
<http://data.bielefeld.de/population/05711000001/31122000/1/1>
    a qb:Observation ;
    sdmx-dimension:refPeriod "2000-12-31"^^xsd:date ;
    sdmx-dimension:refArea <http://data.bielefeld.de/area/05711000001> ;
    sdmx-dimension:sex <http://data.bielefeld.de/code/sex/1> ;
    <http://data.bielefeld.de/dimension/ageGroup> <http://data.bielefeld.de/code/ageGroup/1> ;
    sdmx-measure:obsValue 147 .
```

---

# CSVW kann noch mehr...

- **Multilingualität** – Mehrsprachige Labels und Metadaten
- **TableGroups** – Mehrere Tabellen in einem Metadaten-Dokument
- **primaryKey / foreignKeys** – Relationale Beziehungen zwischen Tabellen
- **required** – Pflichtfelder definieren
- **null** – Behandlung leerer Zellen
- **default** – Standardwerte für fehlende Daten
- **separator** – Multi-Value-Spalten (Listen in einer Zelle)
- **ordered** – Sortierreihenfolge von Werten
- ...

---

# Tools

**Validatoren:**
- [CSVLint](https://csvlint.io/) - Online-Validierung von CSV und CSVW (Web, API und CLI)

**Konverter:**
- [csv2rdf](https://github.com/cldf/csv2rdf) (CLI) 
- [COW](https://github.com/CLARIAH/COW) (GUI)

**Bibliotheken:**
- Ruby:  [RDF:\:Tabular](https://github.com/ruby-rdf/rdf-tabular)
- Python: [`csvw`](https://github.com/cldf/csvw)
- R: [`csvwr`](https://github.com/Robsteranium/csvwr)

---

# Ressourcen

- [W3C CSVW Primer](https://www.w3.org/TR/tabular-data-primer/)
- [UK Gov Best Practices](https://www.gov.uk/government/collections/metadata-standards-for-sharing-and-publishing-data)

---

<!-- _class: lead -->

# Zusammenfassung

Mit CSVW bekommen wir:

- Selbstbeschreibende Daten statt externer Dokumentation
- Automatische Validierung von Struktur und Inhalten
- Standardisierte Transformation zu RDF und JSON
- Nahtlose Integration ins Linked Data-Ökosystem
- Zero-Edit-Prinzip: CSV bleibt unverändert

---

# Fragen?
