package se.iths.lucas.databaslaboration.model;

import java.time.LocalDate;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;

public class Anstalld {

    private final int anstalldId;
    private final String fornamn;
    private final String efternamn;
    private final String epost;
    private final LocalDate anstallningsdatum;
    private Avdelning avdelning;
    private Passerkort passerkort; // null om personen saknar kort
    // Set så att samma kompetens inte kan läggas till två gånger
    private final Set<Kompetens> kompetenser = new LinkedHashSet<>();

    public Anstalld(int anstalldId, String fornamn, String efternamn, String epost,
                    LocalDate anstallningsdatum, Avdelning avdelning) {
        this.anstalldId = anstalldId;
        this.fornamn = Objects.requireNonNull(fornamn, "förnamn får inte vara null");
        this.efternamn = Objects.requireNonNull(efternamn, "efternamn får inte vara null");
        this.epost = Objects.requireNonNull(epost, "e-post får inte vara null");
        this.anstallningsdatum = Objects.requireNonNull(anstallningsdatum, "anställningsdatum får inte vara null");
        setAvdelning(avdelning);
    }

    public int getAnstalldId() {
        return anstalldId;
    }

    public String getFornamn() {
        return fornamn;
    }

    public String getEfternamn() {
        return efternamn;
    }

    public String getNamn() {
        return fornamn + " " + efternamn;
    }

    public String getEpost() {
        return epost;
    }

    public LocalDate getAnstallningsdatum() {
        return anstallningsdatum;
    }

    public Avdelning getAvdelning() {
        return avdelning;
    }

    public void setAvdelning(Avdelning avdelning) {
        this.avdelning = Objects.requireNonNull(avdelning, "en anställd måste tillhöra en avdelning");
    }

    public Optional<Passerkort> getPasserkort() {
        return Optional.ofNullable(passerkort);
    }

    public void setPasserkort(Passerkort passerkort) {
        this.passerkort = passerkort;
    }

    public Set<Kompetens> getKompetenser() {
        return Collections.unmodifiableSet(kompetenser);
    }

    public boolean addKompetens(Kompetens kompetens) {
        return kompetenser.add(Objects.requireNonNull(kompetens));
    }

    public boolean removeKompetens(Kompetens kompetens) {
        return kompetenser.remove(kompetens);
    }

    public boolean harKompetens(Kompetens kompetens) {
        return kompetenser.contains(kompetens);
    }

    @Override
    public String toString() {
        return getNamn() + " <" + epost + ">";
    }
}
