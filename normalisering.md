# Normalisering – filmuthyrning

## Underlaget

| uthyrningsnummer | datum | kunduppgifter | filmtitel | speltid |
|---|---|---|---|---|
| 101 | 2026-11-01 | Anna Berg, anna@example.com, 070-1111111 | Stjärnresan | 119 min |
| 102 | 2026-11-02 | Erik Lind, erik@example.com, 070-2222222 | Månjakten | 99 min |
| 103 | 2026-11-05 | Anna Berg, anna@example.com, 070-1111111 | Månjakten | 99 min |

Problem jag ser:
- Kunduppgifter innehåller tre saker i samma cell (namn, e-post och telefon).
- Annas uppgifter står två gånger. Om hon byter telefonnummer måste det ändras på flera rader.
- Månjaktens speltid står också två gånger.
- Om uthyrning 102 tas bort försvinner allt om Erik.

## Steg 1 – Dela upp cellerna

Jag delade upp kunduppgifter i förnamn, efternamn, e-post och telefon. Speltiden blev ett tal i minuter.

| uthyrningsnummer (PK) | datum | fornamn | efternamn | epost | telefon | filmtitel | speltid_min |
|---|---|---|---|---|---|---|---|
| 101 | 2026-11-01 | Anna | Berg | anna@example.com | 070-1111111 | Stjärnresan | 119 |
| 102 | 2026-11-02 | Erik | Lind | erik@example.com | 070-2222222 | Månjakten | 99 |
| 103 | 2026-11-05 | Anna | Berg | anna@example.com | 070-1111111 | Månjakten | 99 |

Nu har varje cell bara ett värde, så det går att söka på t.ex. e-post.
**Kvarstår:** Anna och Månjakten upprepas fortfarande.

## Steg 2 – Hitta det som upprepas

- Namn och telefon hör ihop med e-posten, alltså med kunden, och inte med uthyrningen.
- Speltiden hör ihop med filmtiteln.

Därför upprepas de på varje rad där samma kund eller film finns med. Kunden och filmen borde ha egna tabeller.

## Steg 3 – Bryt ut kund

**kund**

| epost (PK) | fornamn | efternamn | telefon |
|---|---|---|---|
| anna@example.com | Anna | Berg | 070-1111111 |
| erik@example.com | Erik | Lind | 070-2222222 |

**uthyrning**

| uthyrningsnummer (PK) | datum | epost (FK) | filmtitel | speltid_min |
|---|---|---|---|---|
| 101 | 2026-11-01 | anna@example.com | Stjärnresan | 119 |
| 102 | 2026-11-02 | erik@example.com | Månjakten | 99 |
| 103 | 2026-11-05 | anna@example.com | Månjakten | 99 |

Nu står Annas uppgifter bara på ett ställe. Hennes e-post finns fortfarande två gånger i uthyrning, men den används bara för att koppla ihop tabellerna.
**Kvarstår:** Speltiden för Månjakten upprepas.

## Steg 4 – Bryt ut film

**film**

| filmtitel (PK) | speltid_min |
|---|---|
| Stjärnresan | 119 |
| Månjakten | 99 |

**uthyrning**

| uthyrningsnummer (PK) | datum | epost (FK) | filmtitel (FK) |
|---|---|---|---|
| 101 | 2026-11-01 | anna@example.com | Stjärnresan |
| 102 | 2026-11-02 | erik@example.com | Månjakten |
| 103 | 2026-11-05 | anna@example.com | Månjakten |

Nu upprepas inga fakta längre. Kunder och filmer kan också finnas kvar även om en uthyrning tas bort.

## Steg 5 – Nycklar

E-post och filmtitel fungerar som nycklar, men om Anna byter e-post måste den ändras i alla hennes uthyrningar också. Det är samma problem som innan. Därför lade jag till `kund_id` och `film_id` med AUTO_INCREMENT. E-post och titel får vara UNIQUE i stället. Uthyrningsnumret är redan unikt, så det får vara kvar som PK.

## Färdig struktur

**kund**

| kund_id (PK) | fornamn | efternamn | epost | telefon |
|---|---|---|---|---|
| 1 | Anna | Berg | anna@example.com | 070-1111111 |
| 2 | Erik | Lind | erik@example.com | 070-2222222 |

**film**

| film_id (PK) | filmtitel | speltid_min |
|---|---|---|
| 1 | Stjärnresan | 119 |
| 2 | Månjakten | 99 |

**uthyrning**

| uthyrningsnummer (PK) | datum | kund_id (FK) | film_id (FK) |
|---|---|---|---|
| 101 | 2026-11-01 | 1 | 1 |
| 102 | 2026-11-02 | 2 | 2 |
| 103 | 2026-11-05 | 1 | 2 |

- `uthyrning.kund_id` hänvisar till `kund.kund_id`
- `uthyrning.film_id` hänvisar till `film.film_id`

**Relationer:**
- kund – uthyrning: en till många (en kund kan hyra flera gånger, en uthyrning har en kund)
- film – uthyrning: en till många (en film kan hyras flera gånger, en uthyrning har en film)
- Kund och film har alltså en många-till-många-relation via uthyrning.

All information finns kvar. Om man joinar ihop de tre tabellerna på kund_id och film_id får man tillbaka samma tre rader som i underlaget.
