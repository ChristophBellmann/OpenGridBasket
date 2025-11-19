#!/bin/bash

# Prüfen, ob eine Datei als Argument übergeben wurde
if [ -z "$1" ]; then
    echo "Fehler: Bitte geben Sie den Namen der STL-Datei als Argument an."
    echo "Beispiel: $0 meine_datei.stl"
    exit 1
fi

# Die Variable STL_FILE nimmt den Wert des ersten Arguments ($1) an
export STL_FILE="$1"

export DATE=$(date +%F,%T)

ADMESH_OUTPUT=$(admesh "$STL_FILE" 2>&1)

# parsen: Die gesamte Größen-Sektion extrahieren
# grep sucht nach der Zeile mit 'Min X' und extrahiert den Wert
MIN_X=$(echo "$ADMESH_OUTPUT" | grep 'Min X =' | awk -F'[,=]' '{print $2}' | tr -d ' ')
MAX_X=$(echo "$ADMESH_OUTPUT" | grep 'Min X =' | awk -F'[,=]' '{print $4}' | tr -d ' ')
MIN_Y=$(echo "$ADMESH_OUTPUT" | grep 'Min Y =' | awk -F'[,=]' '{print $2}' | tr -d ' ')
MAX_Y=$(echo "$ADMESH_OUTPUT" | grep 'Min Y =' | awk -F'[,=]' '{print $4}' | tr -d ' ')
MIN_Z=$(echo "$ADMESH_OUTPUT" | grep 'Min Z =' | awk -F'[,=]' '{print $2}' | tr -d ' ')
MAX_Z=$(echo "$ADMESH_OUTPUT" | grep 'Min Z =' | awk -F'[,=]' '{print $4}' | tr -d ' ')

# Berechnung der tatsächlichen Länge, Breite, Höhe mit 'bc'

LENGTH=$(echo "scale=0; ($MAX_X - $MIN_X) / 1" | bc)
WIDTH=$(echo "scale=0; ($MAX_Y - $MIN_Y) / 1" | bc)
HEIGHT=$(echo "scale=0; ($MAX_Z - $MIN_Z) / 1" | bc)

# Berechnung der tatsächlichen Länge, Breite, Höhe mit 'bc'
# bc kann nun dank LC_NUMERIC="C" mit den Punkten umgehen
LENGTH=$(echo "scale=2; ($MAX_X - $MIN_X)" | bc)
WIDTH=$(echo "scale=2; ($MAX_Y - $MIN_Y)" | bc)
HEIGHT=$(echo "scale=2; ($MAX_Z - $MIN_Z)" | bc)

# Ausgabe der Ergebnisse
echo "### Datei: ${STL_FILE}.stl @ Datum: ${DATE}"
echo "Länge:  ${LENGTH%.*} mm"
echo "Breite: ${WIDTH%.*} mm"
echo "Höhe:   ${HEIGHT%.*} mm"

