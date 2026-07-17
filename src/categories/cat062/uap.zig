pub const max_frn = 28;

pub const DataItem = enum(u16) {
    I062_010, // FRN 1 - Data Source Identifier
    //           FRN 2 - Spare
    I062_015, // FRN 3 - Service Identification
    I062_070, // FRN 4 - Time Of Track Information
    I062_105, // FRN 5 - Position WGS-84
    I062_100, // FRN 6 - Calculated Track Position (Cartesian)
    I062_185, // FRN 7 - Velocity
    I062_210, // FRN 8 - Calculated Acceleration (Cartesian)
    I062_060, // FRN 9 - Track Mode 3/A Code
    I062_245, // FRN 10 - Target Identification
    I062_380, // FRN 11 - Aircraft Derived Data
    I062_040, // FRN 12 - Track Number
    I062_080, // FRN 13 - Track Status - version 1.21
    I062_290, // FRN 14 - System Track Update Ages
    I062_200, // FRN 15 - Mode of Movement
    I062_295, // FRN 16 - Track Data Ages
    I062_136, // FRN 17 - Calculated Track Geometric Altitude
    I062_130, // FRN 18 - Calculated Track Barometric Altitude
    I062_135, // FRN 19 - Calculated Track Barometric Altitude Rate
    I062_220, // FRN 20 - Calculated Rate of Climb/Descent
    I062_390, // FRN 21 - Flight Plan Related Data
    I062_270, // FRN 22 - Target Size & Orientation
    I062_300, // FRN 23 - Vehicle Fleet Identification
    I062_110, // FRN 24 - Mode-5 Data Reports & Extended Mode 1 Code
    I062_120, // FRN 25 - Track Mode-2 Code
    I062_510, // FRN 26 - Composed Track Number
    I062_500, // FRN 27 - Estimated Accuracies
    I062_340, // FRN 28 - Measured Information
    _,
};

pub const lookup = [_]?DataItem{
    null,
    .I062_010, // FRN 1 - Data Source Identifier
    null, //FRN 2 - Spare
    .I062_015, // FRN 3 - Service Identification
    .I062_070, // FRN 4 - Time Of Track Information
    .I062_105, // FRN 5 - Position WGS-84
    .I062_100, // FRN 6 - Calculated Track Position (Cartesian)
    .I062_185, // FRN 7 - Velocity
    .I062_210, // FRN 8 - Calculated Acceleration (Cartesian)
    .I062_060, // FRN 9 - Track Mode 3/A Code
    .I062_245, // FRN 10 - Target Identification
    .I062_380, // FRN 11 - Aircraft Derived Data
    .I062_040, // FRN 12 - Track Number
    .I062_080, // FRN 13 - Track Status - version 1.21
    .I062_290, // FRN 14 - System Track Update Ages
    .I062_200, // FRN 15 - Mode of Movement
    .I062_295, // FRN 16 - Track Data Ages
    .I062_136, // FRN 17 - Calculated Track Geometric Altitude
    .I062_130, // FRN 18 - Calculated Track Barometric Altitude
    .I062_135, // FRN 19 - Calculated Track Barometric Altitude Rate
    .I062_220, // FRN 20 - Calculated Rate of Climb/Descent
    .I062_390, // FRN 21 - Flight Plan Related Data
    .I062_270, // FRN 22 - Target Size & Orientation
    .I062_300, // FRN 23 - Vehicle Fleet Identification
    .I062_110, // FRN 24 - Mode-5 Data Reports & Extended Mode 1 Code
    .I062_120, // FRN 25 - Track Mode-2 Code
    .I062_510, // FRN 26 - Composed Track Number
    .I062_500, // FRN 27 - Estimated Accuracies
    .I062_340, // FRN 28 - Measured Information
};

pub fn itemFromFrnFast(frn: usize) ?DataItem {
    if (frn >= lookup.len)
        return null;

    return lookup[frn];
}
