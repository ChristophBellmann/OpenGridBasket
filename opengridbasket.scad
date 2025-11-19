////////////////////////////////////////////////////////////
//   Gestauchte openGridLite-Boards mit Connector-Löchern
//   - Floor: Board_Height = 5 → Y-stretch -14 mm
//   - X-Wände: Board_Width = 5 → X-stretch -14 mm
//   - alle Boards: Lite-Version
////////////////////////////////////////////////////////////

include <BOSL2/std.scad>;
use <openGrid/openGrid.scad>;
use <openGrid/opengrid-snap.scad>;

// Export-Steuerung
export_mode = "assembled";    // "assembled" oder "flat"
export_id   = "none";         // welcher Flat-Export (siehe flat_export())

// Wir benutzen überall Lite
Full_or_Lite           = "Lite";
Chamfers               = "Corners";
Screw_Mounting         = "None";
Connector_Holes        = true;
Connector_Holes_Bottom = true;
Connector_Holes_Top    = true;
Connector_Holes_Left   = true;
Connector_Holes_Right  = true;

tileSize = 28;

// Stauchung für alle 5er-Dimensionen
extra_len_5  = -14;             // -14 mm Gesamtlänge
shift_half_y = -extra_len_5/2;  // 7 mm, um die Wände in Y zusammenzuschieben

////////////////////////////////////////////////////////////
// Original-Connector-Profil aus openGrid (Top-Level)
////////////////////////////////////////////////////////////

module connector_cutout_delete_tool(anchor = CENTER, spin = 0, orient = UP) {
    connector_cutout_radius        = 2.6;
    connector_cutout_dimple_radius = 2.7;
    connector_cutout_separation    = 2.5;
    connector_cutout_height        = 2.4;
    dimple_radius                  = 0.75 / 2;

    attachable(anchor, spin, orient,
               size=[connector_cutout_radius * 2 - 0.1,
                     connector_cutout_radius * 2,
                     connector_cutout_height]) {
        tag_scope()
            translate([-connector_cutout_radius + 0.05,
                       0,
                      -connector_cutout_height / 2])
                render()
                    half_of(RIGHT, s = connector_cutout_dimple_radius * 4)
                        linear_extrude(height = connector_cutout_height)
                            union() {
                                left(0.1)
                                    diff() {
                                        $fn = 50;
                                        hull()
                                            xcopies(spacing=connector_cutout_radius * 2)
                                                circle(r=connector_cutout_radius);
                                        tag("remove")
                                            right(connector_cutout_radius - connector_cutout_separation)
                                                ycopies(spacing=(connector_cutout_radius + connector_cutout_separation) * 2)
                                                    circle(r=connector_cutout_dimple_radius);
                                    }
                                rect([1,
                                      connector_cutout_separation * 2
                                      - (connector_cutout_dimple_radius
                                         - connector_cutout_separation)],
                                     rounding=[0,-.25,-.25,0],
                                     $fn=32,
                                     corner_flip=true,
                                     anchor=LEFT);
                            }
        children();
    }
}

////////////////////////////////////////////////////////////
// Hilfsfunktionen: Positionen der Connector-Löcher
// (immer mittig zwischen den Tiles)
////////////////////////////////////////////////////////////

// Y-Positionen der Löcher entlang eines Board_Height (N Tiles)
function connector_y_positions(Board_Height, pitch) =
    [ for (i = [0 : Board_Height - 2])
        (i - (Board_Height - 2)/2) * pitch
    ];

// X-Positionen der Löcher entlang eines Board_Width (N Tiles)
function connector_x_positions(Board_Width, pitch) =
    [ for (i = [0 : Board_Width - 2])
        (i - (Board_Width - 2)/2) * pitch
    ];

////////////////////////////////////////////////////////////
// Wrapper: Lite-Board in Y gestaucht, danach Löcher setzen
////////////////////////////////////////////////////////////

module squashed_openGridLite_y(Board_Width, Board_Height, extra_y) {

    H  = Board_Height * tileSize;
    Hs = H + extra_y;                // neue Gesamthöhe
    sy = Hs / H;                     // Stauchfaktor in Y

    // 1) Board gestaucht (ohne Löcher)
    difference() {
        scale([1, sy, 1])
            openGridLite(
                Board_Width       = Board_Width,
                Board_Height      = Board_Height,
                tileSize          = tileSize,
                Screw_Mounting    = Screw_Mounting,
                Chamfers          = Chamfers,
                Add_Adhesive_Base = false,
                Connector_Holes   = false,  // wichtig!
                anchor            = CENTER
            );

        // 2) Connector-Löcher nach dem Stauchen
        //    Wir platzieren sie direkt im gestauchten Koordinatensystem.

        tilePitchY = Hs / Board_Height;  // Abstand der Tile-Zeilen nach Stauchung
        tilePitchX = tileSize;           // X bleibt unverändert

        // ---- Seiten rechts / links (entlang Y) ----
        if (Board_Height > 1) {
            y_list = connector_y_positions(Board_Height, tilePitchY);

            // rechte Seite (+X)
            if (Connector_Holes_Right)
                for (ypos = y_list)
                    translate([Board_Width * tileSize / 2 + 0.005, ypos, 0])
                        // gleiche Ausrichtung wie im Original
                        zrot(180)
                            connector_cutout_delete_tool(anchor=LEFT);

            // linke Seite (-X)
            if (Connector_Holes_Left)
                for (ypos = y_list)
                    translate([-Board_Width * tileSize / 2 - 0.005, ypos, 0])
                        connector_cutout_delete_tool(anchor=LEFT);
        }

        // ---- Seiten oben / unten (entlang X) ----
        if (Board_Width > 1) {
            x_list = connector_x_positions(Board_Width, tilePitchX);

            // oben (+Y)
            if (Connector_Holes_Top)
                for (xpos = x_list)
                    translate([xpos, Hs / 2 + 0.005, 0])
                        zrot(-90)
                            connector_cutout_delete_tool(anchor=LEFT);

            // unten (-Y)
            if (Connector_Holes_Bottom)
                for (xpos = x_list)
                    translate([xpos, -Hs / 2 - 0.005, 0])
                        zrot(90)
                            connector_cutout_delete_tool(anchor=LEFT);
        }
    }
}

////////////////////////////////////////////////////////////
// Wrapper: Lite-Board in X gestaucht, danach Löcher setzen
////////////////////////////////////////////////////////////

module squashed_openGridLite_x(Board_Width, Board_Height, extra_x) {

    W  = Board_Width * tileSize;
    Ws = W + extra_x;                 // neue Gesamtbreite
    sx = Ws / W;                      // Stauchfaktor in X

    difference() {
        // 1) Board gestaucht in X
        scale([sx, 1, 1])
            openGridLite(
                Board_Width       = Board_Width,
                Board_Height      = Board_Height,
                tileSize          = tileSize,
                Screw_Mounting    = Screw_Mounting,
                Chamfers          = Chamfers,
                Add_Adhesive_Base = false,
                Connector_Holes   = false,
                anchor            = CENTER
            );

        // 2) Löcher im gestauchten System setzen
        tilePitchX = Ws / Board_Width; // neue Breite pro Tile
        tilePitchY = tileSize;         // Y unverändert

        // ---- Seiten rechts / links (entlang Y) ----
        if (Board_Height > 1) {
            y_list = connector_y_positions(Board_Height, tilePitchY);

            // rechte Seite (+X)
            if (Connector_Holes_Right)
                for (ypos = y_list)
                    translate([Ws / 2 + 0.005, ypos, 0])
                        zrot(180)
                            connector_cutout_delete_tool(anchor=LEFT);

            // linke Seite (-X)
            if (Connector_Holes_Left)
                for (ypos = y_list)
                    translate([-Ws / 2 - 0.005, ypos, 0])
                        connector_cutout_delete_tool(anchor=LEFT);
        }

        // ---- Seiten oben / unten (entlang X) ----
        if (Board_Width > 1) {
            x_list = connector_x_positions(Board_Width, tilePitchX);

            // oben (+Y)
            if (Connector_Holes_Top)
                for (xpos = x_list)
                    translate([xpos, Board_Height * tileSize / 2 + 0.005, 0])
                        zrot(-90)
                            connector_cutout_delete_tool(anchor=LEFT);

            // unten (-Y)
            if (Connector_Holes_Bottom)
                for (xpos = x_list)
                    translate([xpos, -Board_Height * tileSize / 2 - 0.005, 0])
                        zrot(90)
                            connector_cutout_delete_tool(anchor=LEFT);
        }
    }
}

////////////////////////////////////////////////////////////
// Panel-Geometrien (alles Lite)
////////////////////////////////////////////////////////////

// Floor: 9 × 5, in Y gestaucht
module panel_geom_floor_0_0() {
    squashed_openGridLite_y(Board_Width=9, Board_Height=5, extra_y=extra_len_5);
}

module panel_geom_floor_1_0() {
    squashed_openGridLite_y(Board_Width=9, Board_Height=5, extra_y=extra_len_5);
}

// Y-Wände: NICHT gestaucht – Original openGridLite
module panel_geom_wall_posY_0_0() {
    openGridLite(Board_Width=9, Board_Height=8, tileSize=tileSize,
                 Screw_Mounting=Screw_Mounting, Chamfers=Chamfers,
                 Connector_Holes=Connector_Holes, Add_Adhesive_Base=false,
                 anchor=CENTER);
}
module panel_geom_wall_negY_0_0() { panel_geom_wall_posY_0_0(); }

module panel_geom_wall_posY_0_1() { panel_geom_wall_posY_0_0(); }
module panel_geom_wall_negY_0_1() { panel_geom_wall_posY_0_0(); }

module panel_geom_wall_posY_0_2() {
    openGridLite(Board_Width=9, Board_Height=7, tileSize=tileSize,
                 Screw_Mounting=Screw_Mounting, Chamfers=Chamfers,
                 Connector_Holes=Connector_Holes, Add_Adhesive_Base=false,
                 anchor=CENTER);
}
module panel_geom_wall_negY_0_2() { panel_geom_wall_posY_0_2(); }

module panel_geom_wall_posY_1_0() { panel_geom_wall_posY_0_0(); }
module panel_geom_wall_negY_1_0() { panel_geom_wall_posY_0_0(); }
module panel_geom_wall_posY_1_1() { panel_geom_wall_posY_0_0(); }
module panel_geom_wall_negY_1_1() { panel_geom_wall_posY_0_0(); }
module panel_geom_wall_posY_1_2() { panel_geom_wall_posY_0_2(); }
module panel_geom_wall_negY_1_2() { panel_geom_wall_posY_0_2(); }

// X-Wände: 5 Tiles breit → in X gestaucht
module panel_geom_wall_posX_0_0() {
    squashed_openGridLite_x(Board_Width=5, Board_Height=8, extra_x=extra_len_5);
}
module panel_geom_wall_negX_0_0() { panel_geom_wall_posX_0_0(); }

module panel_geom_wall_posX_0_1() {
    squashed_openGridLite_x(Board_Width=5, Board_Height=8, extra_x=extra_len_5);
}
module panel_geom_wall_negX_0_1() { panel_geom_wall_posX_0_1(); }

module panel_geom_wall_posX_0_2() {
    squashed_openGridLite_x(Board_Width=5, Board_Height=7, extra_x=extra_len_5);
}
module panel_geom_wall_negX_0_2() { panel_geom_wall_posX_0_2(); }

////////////////////////////////////////////////////////////
// Zusammenbau wie vorher, plus Y-Shift
////////////////////////////////////////////////////////////

module artifact_assembled() {
  union() {
    // Böden
    color([0.600, 0.450, 0.800])
      multmatrix([[1,0,0,-126],[0,1,0,0],[0,0,1,2],[0,0,0,1]])
        panel_geom_floor_0_0();

    color([0.900, 0.550, 0.750])
      multmatrix([[1,0,0,126],[0,1,0,0],[0,0,1,2],[0,0,0,1]])
        panel_geom_floor_1_0();

    // posY-Wände nach innen (-shift_half_y)
    translate([0,-shift_half_y,0]) {
      color([0.600,0.450,0.800])
        multmatrix([[1,0,0,-126],[0,0,1,72],[0,1,0,116],[0,0,0,1]])
          panel_geom_wall_posY_0_0();
      color([0.900,0.550,0.750])
        multmatrix([[1,0,0,-126],[0,0,1,72],[0,1,0,340],[0,0,0,1]])
          panel_geom_wall_posY_0_1();
      color([0.400,0.750,0.850])
        multmatrix([[1,0,0,-126],[0,0,1,72],[0,1,0,550],[0,0,0,1]])
          panel_geom_wall_posY_0_2();
      color([0.900,0.550,0.750])
        multmatrix([[1,0,0,126],[0,0,1,72],[0,1,0,116],[0,0,0,1]])
          panel_geom_wall_posY_1_0();
      color([0.400,0.750,0.850])
        multmatrix([[1,0,0,126],[0,0,1,72],[0,1,0,340],[0,0,0,1]])
          panel_geom_wall_posY_1_1();
      color([0.550,0.650,0.300])
        multmatrix([[1,0,0,126],[0,0,1,72],[0,1,0,550],[0,0,0,1]])
          panel_geom_wall_posY_1_2();
    }

    // negY-Wände nach innen (+shift_half_y)
    translate([0,shift_half_y,0]) {
      color([0.600,0.450,0.800])
        multmatrix([[1,0,0,-126],[0,0,-1,-72],[0,1,0,116],[0,0,0,1]])
          panel_geom_wall_negY_0_0();
      color([0.900,0.550,0.750])
        multmatrix([[1,0,0,-126],[0,0,-1,-72],[0,1,0,340],[0,0,0,1]])
          panel_geom_wall_negY_0_1();
      color([0.400,0.750,0.850])
        multmatrix([[1,0,0,-126],[0,0,-1,-72],[0,1,0,550],[0,0,0,1]])
          panel_geom_wall_negY_0_2();
      color([0.900,0.550,0.750])
        multmatrix([[1,0,0,126],[0,0,-1,-72],[0,1,0,116],[0,0,0,1]])
          panel_geom_wall_negY_1_0();
      color([0.400,0.750,0.850])
        multmatrix([[1,0,0,126],[0,0,-1,-72],[0,1,0,340],[0,0,0,1]])
          panel_geom_wall_negY_1_1();
      color([0.550,0.650,0.300])
        multmatrix([[1,0,0,126],[0,0,-1,-72],[0,1,0,550],[0,0,0,1]])
          panel_geom_wall_negY_1_2();
    }

    // X-Wände (5er-Breite gestaucht)
    color([0.850,0.650,0.250])
      multmatrix([[0,0,1,254],[1,0,0,0],[0,1,0,116],[0,0,0,1]])
        panel_geom_wall_posX_0_0();
    color([0.850,0.650,0.250])
      multmatrix([[0,0,-1,-254],[1,0,0,0],[0,1,0,116],[0,0,0,1]])
        panel_geom_wall_negX_0_0();

    color([0.600,0.450,0.800])
      multmatrix([[0,0,1,254],[1,0,0,0],[0,1,0,340],[0,0,0,1]])
        panel_geom_wall_posX_0_1();
    color([0.600,0.450,0.800])
      multmatrix([[0,0,-1,-254],[1,0,0,0],[0,1,0,340],[0,0,0,1]])
        panel_geom_wall_negX_0_1();

    color([0.900,0.550,0.750])
      multmatrix([[0,0,1,254],[1,0,0,0],[0,1,0,550],[0,0,0,1]])
        panel_geom_wall_posX_0_2();
    color([0.900,0.550,0.750])
      multmatrix([[0,0,-1,-254],[1,0,0,0],[0,1,0,550],[0,0,0,1]])
        panel_geom_wall_negX_0_2();
  }
}

// -----------------------------------------------------
// Flach-Export: einzelne oder gepaarte Panels fürs Drucken
// -----------------------------------------------------

module flat_export() {

    spacing = 10;   // Abstand zwischen zwei Teilen (mm)

    // ----- Pärchen -----

    // 1) Erste beiden 5x7 Tiles (X-Wände 5x7)
    if (export_id == "pair_5x7") {
        W = 5 * tileSize + extra_len_5;       // effektive Breite gestauchter 5x-Boards
        dx = W/2 + spacing/2;

        translate([-dx, 0, 0]) panel_geom_wall_posX_0_2();
        translate([ dx, 0, 0]) panel_geom_wall_negX_0_2();
    }

    // 2) Nächste beiden 5x8 Tiles (X-Wände 5x8)
    else if (export_id == "pair_5x8") {
        W = 5 * tileSize + extra_len_5;
        dx = W/2 + spacing/2;

        translate([-dx, 0, 0]) panel_geom_wall_posX_0_0();
        translate([ dx, 0, 0]) panel_geom_wall_negX_0_0();
    }

    // 3) "5x9" = deine beiden Böden (9x5 Boards nebeneinander)
    else if (export_id == "pair_5x9") {
        W = 9 * tileSize;       // Böden sind in X nicht gestaucht
        dx = W/2 + spacing/2;

        translate([-dx, 0, 0]) panel_geom_floor_0_0();
        translate([ dx, 0, 0]) panel_geom_floor_1_0();
    }

    // ----- Einzelteile (Beispiele – nach Bedarf erweitern) -----

    else if (export_id == "floor_0_0") {
        panel_geom_floor_0_0();
    }
    else if (export_id == "floor_1_0") {
        panel_geom_floor_1_0();
    }

    else if (export_id == "wall_posY_0_0") {
        panel_geom_wall_posY_0_0();
    }
    else if (export_id == "wall_posY_0_1") {
        panel_geom_wall_posY_0_1();
    }
    else if (export_id == "wall_posY_0_2") {
        panel_geom_wall_posY_0_2();
    }
    else if (export_id == "wall_posY_1_0") {
        panel_geom_wall_posY_1_0();
    }
    else if (export_id == "wall_posY_1_1") {
        panel_geom_wall_posY_1_1();
    }
    else if (export_id == "wall_posY_1_2") {
        panel_geom_wall_posY_1_2();
    }

    else if (export_id == "wall_posX_0_0") {
        panel_geom_wall_posX_0_0();
    }
    else if (export_id == "wall_posX_0_1") {
        panel_geom_wall_posX_0_1();
    }
    else if (export_id == "wall_posX_0_2") {
        panel_geom_wall_posX_0_2();
    }

    // nach Bedarf weitere IDs ergänzen
}

if (export_mode == "assembled")
    artifact_assembled();
else if (export_mode == "flat")
    flat_export();
