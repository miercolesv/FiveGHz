enum Band { BandUnknown, Band24, Band5 };

static inline enum Band bandForXS(long channel, long flags) {
    if (channel >= 1 && channel <= 14) return Band24;
    if (channel >= 32 && channel <= 177) return Band5;
    switch (flags & 0x18) {
        case 0x08: return Band24;
        case 0x10: return Band5;
        default: return BandUnknown;
    }
}
