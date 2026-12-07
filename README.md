# Laboration 2 – Personalregister

SQL-filen heter `laboration2.sql` och Java-koden ligger i `src/main/java`.
Normaliseringen (del 2) finns i `normalisering.md`.

## Databas och användare

Som root skapade jag databasen `database1` och användaren `lucas2`. Jag gav användaren bara rättigheter i `database1`.

Detta kontrollerade jag med `SELECT CURRENT_USER();` och `DATABASE();`

![Användare](bilder/anvandare.png)

## Modellering

**Entiteter:** Avdelning, Anställd, Passerkort (och Kompetens för VG).

**Attribut:**

- Avdelning: namn, kontorsort
- Anställd: förnamn, efternamn, e-post (unik), anställningsdatum
- Passerkort: kortnummer (unikt), utfärdandedatum, sista giltighetsdag
- Kompetens: namn (unikt), beskrivning

**Relationer:**

- Avdelning – Anställd: en till många. En anställd måste ha en avdelning, men en avdelning kan sakna anställda.
- Anställd – Passerkort: en till en (valfri). En anställd kan ha högst ett kort, och ett kort tillhör alltid en
  anställd.
- Anställd – Kompetens: många till många. En anställd kan ha flera kompetenser och en kompetens kan finnas hos flera
  anställda.

### Tabeller och nycklar

Alla tabeller har ett id med AUTO_INCREMENT som primärnyckel. Jag valde det i stället för t.ex. e-post eftersom e-post
kan ändras. E-post och kortnummer har UNIQUE istället.

- `anstalld.avdelning_id` är en FK till avdelning och NOT NULL, så en anställd måste ha en avdelning som finns.
- `passerkort.anstalld_id` är en FK till anstalld och UNIQUE, så samma anställd inte kan få två kort. FK:n ligger i
  passerkort eftersom det är kortet som är valfritt.
- Många-till-många går inte att lösa med en FK, så jag gjorde kopplingstabellen `anstalld_kompetens`. Primärnyckeln är
  (anstalld_id, kompetens_id), så samma kompetens inte kan läggas till två gånger på samma person.

Datatyper: VARCHAR för text, DATE för datum och INT för id. Kortnummer är VARCHAR eftersom det innehåller bokstäver.

### Datamodell

```mermaid
erDiagram
    AVDELNING ||--o{ ANSTALLD: har
    ANSTALLD ||--o| PASSERKORT: har
    ANSTALLD ||--o{ ANSTALLD_KOMPETENS: har
    KOMPETENS ||--o{ ANSTALLD_KOMPETENS: ""

    AVDELNING {
        int avdelning_id PK
        varchar namn
        varchar kontorsort
    }
    ANSTALLD {
        int anstalld_id PK
        varchar fornamn
        varchar efternamn
        varchar epost UK
        date anstallningsdatum
        int avdelning_id FK
    }
    PASSERKORT {
        int passerkort_id PK
        varchar kortnummer UK
        date utfardandedatum
        date sista_giltighetsdag
        int anstalld_id FK, UK
    }
    KOMPETENS {
        int kompetens_id PK
        varchar namn UK
        varchar beskrivning
    }
    ANSTALLD_KOMPETENS {
        int anstalld_id PK, FK
        int kompetens_id PK, FK
    }
```

## Testdata

- IT har tre anställda, Ekonomi två och HR en. Marknad har inga anställda.
- Sara och Maria har inget passerkort.
- Anna har tre kompetenser och SQL finns hos flera anställda.
- Maria har inga kompetenser och ingen har Kubernetes.

## SQL-frågor

### G1 – Anställda med avdelning (INNER JOIN)

![G1](bilder/g1.png)

Alla anställda visas med sin avdelning. Marknad syns inte eftersom INNER JOIN bara visar rader som matchar i båda
tabellerna.

### G2 – Avdelningar med anställda (LEFT JOIN)

![G2](bilder/g2.png)

Här utgår jag från avdelning. LEFT JOIN tar med alla avdelningar, så Marknad finns med fast den har NULL som namn på
anställd.

### VG1 – Anställda med avdelning och passerkort

![VG1](bilder/vg1.png)

Passerkortet hämtas med LEFT JOIN. Därför syns Sara och Maria fast de inte har något kort, och de får NULL som
kortnummer.

### VG2 – Avdelningar med anställda och passerkort

![VG2](bilder/vg2.png)

Båda kopplingarna är LEFT JOIN så att både Marknad och de anställda utan kort finns med.

### VG3 – All info om en anställd

Jag valde Anna eftersom hon har tre kompetenser.

![VG3 Anna](bilder/vg3anna.png)

Anna blir tre rader eftersom hon har tre rader i `anstalld_kompetens`. Varje kompetens ger en egen rad, och resten av
hennes uppgifter upprepas på varje rad.

Sedan körde jag samma fråga för Sara (inget kort) och Maria (inget kort och inga kompetenser):

![VG3 Sara](bilder/vg3sara.png)

![VG3 Maria](bilder/vg3maria.png)

Båda syns fortfarande eftersom frågan utgår från anstalld och allt annat är LEFT JOIN. Det som saknas blir NULL. Med
INNER JOIN hade de inte visats alls.

### VG4 – INNER JOIN och LEFT JOIN

INNER JOIN:

![VG4 inner](bilder/vg4inner.png)

LEFT JOIN:

![VG4 left](bilder/vg4left.png)

Marknad försvinner med INNER JOIN eftersom ingen anställd har den avdelningen och det därför inte finns någon matchning.
Med LEFT JOIN tas alla rader från avdelning (vänster tabell) med ändå. Förnamn och efternamn blir NULL på den raden.

## Java

Klasserna ligger i paketet `model`: `Avdelning`, `Anstalld`, `Passerkort` och `Kompetens`. Varje klass motsvarar en
tabell och fälten motsvarar kolumnerna. DATE blev `LocalDate`.

Relationerna gör jag med referenser till objekt i stället för id:

- `Anstalld` har ett fält `avdelning`. Det måste skickas med i konstruktorn, så en anställd har alltid en avdelning.
- `Anstalld` har ett fält `passerkort` som kan vara null. Eftersom det bara är ett fält kan man inte ha två kort.
- `Anstalld` har en `Set<Kompetens>`. Jag behövde ingen klass för kopplingstabellen eftersom en lista kan hålla flera
  kompetenser. Jag valde Set så att samma kompetens inte kan läggas till två gånger.

Kopplingarna går bara från den anställde, så Avdelning, Passerkort och Kompetens vet inget om vilka anställda de hör
till.
Varje kompetens skapas en gång i `Main`, och samma objekt läggs till på flera anställda. Kubernetes skapas men läggs
inte till på någon.

![Utskrift](bilder/javaoutput.png)
