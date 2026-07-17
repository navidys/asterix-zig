pub const max_frn = 15;

pub const DataItem = enum(u16) {
    I001_010, // FRN 1 - Data Source Identifier
    I001_020, // FRN 2 - Target Report Descriptor
    I001_040, // FRN 3 - Measured Position Polar
    I001_070, // FRN 4 - Mode-3/A Code
    I001_090, // FRN 5 - Mode-C Code
    I001_130, // FRN 6 - Radar Plot Characteristics
    I001_141, // FRN 7 - Truncated Time of Da
    I001_050, // FRN 8 - Mode-2 Code
    I001_120, // FRN 9 - Measured Radial Doppler Speed
    I001_131, // FRN 10 - Received Power
    I001_080, // FRN 11 - Mode-3/A Confidence
    I001_100, // FRN 12 - Mode-C Confidence
    I001_060, // FRN 13 - Mode-2 Confidence
    I001_030, // FRN 14 - Warning/Error
    I001_150, // FRN 15 - Warning/Error
    _,
};

pub const lookup = [_]?DataItem{
    null,
    .I001_010, // FRN 1
    .I001_020, // FRN 2
    .I001_040, // FRN 3
    .I001_070, // FRN 4
    .I001_090, // FRN 5
    .I001_130, // FRN 6
    .I001_141, // FRN 7
    .I001_050, // FRN 8
    .I001_120, // FRN 9
    .I001_131, // FRN 10
    .I001_080, // FRN 11
    .I001_100, // FRN 12
    .I001_060, // FRN 13
    .I001_030, // FRN 14
    .I001_150, // FRN 15
};

pub fn itemFromFrnFast(frn: usize) ?DataItem {
    if (frn >= lookup.len)
        return null;

    return lookup[frn];
}
