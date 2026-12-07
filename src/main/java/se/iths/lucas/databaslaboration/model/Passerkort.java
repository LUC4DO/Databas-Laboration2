package se.iths.lucas.databaslaboration.model;

import java.time.LocalDate;
import java.util.Objects;

public class Passerkort {

    private final int passerkortId;
    private final String kortnummer;
    private final LocalDate utfardandedatum;
    private final LocalDate sistaGiltighetsdag;

    public Passerkort(int passerkortId, String kortnummer,
                      LocalDate utfardandedatum, LocalDate sistaGiltighetsdag) {
        this.passerkortId = passerkortId;
        this.kortnummer = Objects.requireNonNull(kortnummer, "kortnummer får inte vara null");
        this.utfardandedatum = Objects.requireNonNull(utfardandedatum, "utfärdandedatum får inte vara null");
        this.sistaGiltighetsdag = Objects.requireNonNull(sistaGiltighetsdag, "sista giltighetsdag får inte vara null");
        if (sistaGiltighetsdag.isBefore(utfardandedatum)) {
            throw new IllegalArgumentException("Sista giltighetsdag kan inte vara före utfärdandedatum");
        }
    }

    public int getPasserkortId() {
        return passerkortId;
    }

    public String getKortnummer() {
        return kortnummer;
    }

    public LocalDate getUtfardandedatum() {
        return utfardandedatum;
    }

    public LocalDate getSistaGiltighetsdag() {
        return sistaGiltighetsdag;
    }

    @Override
    public String toString() {
        return kortnummer + " (utfärdat " + utfardandedatum + ", giltigt t.o.m. " + sistaGiltighetsdag + ")";
    }
}
