package se.iths.lucas.databaslaboration;

import se.iths.lucas.databaslaboration.model.Anstalld;
import se.iths.lucas.databaslaboration.model.Avdelning;
import se.iths.lucas.databaslaboration.model.Kompetens;
import se.iths.lucas.databaslaboration.model.Passerkort;

import java.time.LocalDate;
import java.util.List;

public class Main {

    static void main() {
        // Avdelningar (Marknad får inga anställda)
        Avdelning it = new Avdelning(1, "IT", "Stockholm");
        Avdelning ekonomi = new Avdelning(2, "Ekonomi", "Göteborg");
        Avdelning hr = new Avdelning(3, "HR", "Malmö");
        Avdelning marknad = new Avdelning(4, "Marknad", "Uppsala");
        List<Avdelning> avdelningar = List.of(it, ekonomi, hr, marknad);

        // Anställda
        Anstalld anna = new Anstalld(1, "Anna", "Svensson", "anna.svensson@foretaget.se", LocalDate.of(2019, 3, 1), it);
        Anstalld erik = new Anstalld(2, "Erik", "Johansson", "erik.johansson@foretaget.se", LocalDate.of(2020, 8, 15), it);
        Anstalld sara = new Anstalld(3, "Sara", "Lindqvist", "sara.lindqvist@foretaget.se", LocalDate.of(2023, 1, 10), it);
        Anstalld johan = new Anstalld(4, "Johan", "Berg", "johan.berg@foretaget.se", LocalDate.of(2018, 5, 20), ekonomi);
        Anstalld maria = new Anstalld(5, "Maria", "Nilsson", "maria.nilsson@foretaget.se", LocalDate.of(2024, 9, 2), ekonomi);
        Anstalld karin = new Anstalld(6, "Karin", "Holm", "karin.holm@foretaget.se", LocalDate.of(2021, 11, 1), hr);
        List<Anstalld> anstallda = List.of(anna, erik, sara, johan, maria, karin);

        // Passerkort (Sara och Maria saknar kort)
        anna.setPasserkort(new Passerkort(1, "PK-1001", LocalDate.of(2025, 1, 15), LocalDate.of(2027, 1, 14)));
        erik.setPasserkort(new Passerkort(2, "PK-1002", LocalDate.of(2025, 2, 1), LocalDate.of(2027, 1, 31)));
        johan.setPasserkort(new Passerkort(3, "PK-1003", LocalDate.of(2024, 6, 10), LocalDate.of(2026, 6, 9)));
        karin.setPasserkort(new Passerkort(4, "PK-1004", LocalDate.of(2025, 3, 20), LocalDate.of(2027, 3, 19)));

        // Kompetenser (Kubernetes hör inte till någon anställd)
        Kompetens java = new Kompetens(1, "Java", "Objektorienterad programmering i Java");
        Kompetens sql = new Kompetens(2, "SQL", "Databasdesign och frågor i SQL");
        Kompetens projektledning = new Kompetens(3, "Projektledning", "Planering och ledning av projekt");
        Kompetens redovisning = new Kompetens(4, "Redovisning", "Bokföring och bokslut");
        Kompetens kubernetes = new Kompetens(5, "Kubernetes", "Drift av containerbaserade system");
        List<Kompetens> kompetenser = List.of(java, sql, projektledning, redovisning, kubernetes);

        // Kopplingar anställd -> kompetens (samma objekt delas, inga kopior)
        anna.addKompetens(java);
        anna.addKompetens(sql);
        anna.addKompetens(projektledning);
        erik.addKompetens(java);
        erik.addKompetens(sql);
        sara.addKompetens(sql);
        johan.addKompetens(sql);
        johan.addKompetens(redovisning);
        karin.addKompetens(projektledning);
        // Maria får inga kompetenser.

        // G3
        rubrik("G3: Anställda med avdelning och eventuellt passerkort");
        for (Anstalld a : anstallda) {
            String kort = a.getPasserkort()
                    .map(Passerkort::getKortnummer)
                    .orElse("inget passerkort");
            IO.println("%-18s | %-20s | %s".formatted(a.getNamn(), a.getAvdelning(), kort));
        }

        // VG5
        rubrik("VG5: En anställds samlade uppgifter");
        skrivUtDetaljer(anna);

        rubrik("VG5: Samma kompetens kopplad till flera anställda");
        for (Kompetens k : kompetenser) {
            List<String> namn = anstallda.stream()
                    .filter(a -> a.harKompetens(k))
                    .map(Anstalld::getNamn)
                    .toList();
            IO.println("%-15s -> %s".formatted(k.getNamn(),
                    namn.isEmpty() ? "(ingen anställd har kompetensen ännu)" : String.join(", ", namn)));
        }
        Kompetens annasSql = anna.getKompetenser().stream().filter(k -> k.getNamn().equals("SQL")).findFirst().orElseThrow();
        Kompetens eriksSql = erik.getKompetenser().stream().filter(k -> k.getNamn().equals("SQL")).findFirst().orElseThrow();
        IO.println("Annas och Eriks SQL är samma objekt: " + (annasSql == eriksSql));

        rubrik("VG5: En anställd utan registrerade kompetenser");
        skrivUtDetaljer(maria);

        rubrik("VG5: Samma kompetens kan inte kopplas två gånger");
        boolean tillagd = anna.addKompetens(java);
        IO.println("Försök att lägga till Java igen på Anna: " + (tillagd ? "tillagd" : "nekad, fanns redan"));
        IO.println("Anna har fortfarande " + anna.getKompetenser().size() + " kompetenser.");

        rubrik("Avdelningar och antal anställda");
        for (Avdelning avd : avdelningar) {
            long antal = anstallda.stream().filter(a -> a.getAvdelning() == avd).count();
            IO.println("%-20s %d anställda".formatted(avd, antal));
        }
    }

    private static void skrivUtDetaljer(Anstalld a) {
        IO.println("Id:                " + a.getAnstalldId());
        IO.println("Namn:              " + a.getNamn());
        IO.println("E-post:            " + a.getEpost());
        IO.println("Anställningsdatum: " + a.getAnstallningsdatum());
        IO.println("Avdelning:         " + a.getAvdelning());
        IO.println("Passerkort:        " + a.getPasserkort().map(Passerkort::toString).orElse("inget passerkort"));
        if (a.getKompetenser().isEmpty()) {
            IO.println("Kompetenser:       inga registrerade kompetenser");
        } else {
            IO.println("Kompetenser:");
            a.getKompetenser().forEach(k -> IO.println("  - " + k));
        }
    }

    private static void rubrik(String text) {
        IO.println();
        IO.println("=_= " + text + " =_=");
    }
}
