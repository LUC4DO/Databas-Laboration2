package se.iths.lucas.databaslaboration.model;

import java.util.Objects;

public class Avdelning {

    private final int avdelningId;
    private final String namn;
    private final String kontorsort;

    public Avdelning(int avdelningId, String namn, String kontorsort) {
        this.avdelningId = avdelningId;
        this.namn = Objects.requireNonNull(namn, "namn får inte vara null");
        this.kontorsort = Objects.requireNonNull(kontorsort, "kontorsort får inte vara null");
    }

    public int getAvdelningId() {
        return avdelningId;
    }

    public String getNamn() {
        return namn;
    }

    public String getKontorsort() {
        return kontorsort;
    }

    @Override
    public String toString() {
        return namn + " (" + kontorsort + ")";
    }
}
