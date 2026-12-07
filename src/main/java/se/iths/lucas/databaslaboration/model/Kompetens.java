package se.iths.lucas.databaslaboration.model;

import java.util.Objects;

public class Kompetens {

    private final int kompetensId;
    private final String namn;
    private final String beskrivning;

    public Kompetens(int kompetensId, String namn, String beskrivning) {
        this.kompetensId = kompetensId;
        this.namn = Objects.requireNonNull(namn, "namn får inte vara null");
        this.beskrivning = Objects.requireNonNull(beskrivning, "beskrivning får inte vara null");
    }

    public int getKompetensId() {
        return kompetensId;
    }

    public String getNamn() {
        return namn;
    }

    public String getBeskrivning() {
        return beskrivning;
    }

    @Override
    public String toString() {
        return namn + " - " + beskrivning;
    }
}
