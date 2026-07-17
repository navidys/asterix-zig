pub const max_frn = 14;

pub const DataItem = enum(u16) {
    I001_010 = 10, // Data Source Identifier
    I001_020 = 20, // Target Report Descriptor
    I001_040 = 40, // Measured Position Polar
    I001_070 = 70, // Mode-3/A Code
    I001_090 = 90, // Mode-C Code
    I001_130 = 130, // Radar Plot Characteristics
    I001_141 = 141, // Truncated Time of Da
    I001_050 = 50, // Mode-2 Code
    I001_120 = 120, // Measured Radial Doppler Speed
    I001_131 = 131, // Received Power
    I001_080 = 80, // Mode-3/A Confidence
    I001_100 = 100, // Mode-C Confidence
    I001_060 = 60, // Mode-2 Confidence
    I001_030 = 30, // Warning/Error
    _,
};

pub const lookup = [_]?DataItem{
    null,
    .I001_010,
    .I001_020,
    .I001_040,
    //.I001_070,
    //.I001_090,
    //.I001_130,
    //.I001_141,
    //.I001_050,
    //.I001_120,
    //.I001_131,
    //.I001_080,
    //.I001_100,
    //.I001_060,
    //.I001_030,
};

pub fn itemFromFrnFast(frn: usize) ?DataItem {
    if (frn >= lookup.len)
        return null;

    return lookup[frn];
}
