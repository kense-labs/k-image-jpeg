namespace image_jpeg_core;

import std;

inline fn u16_be(buf: const u8[:], off: i64) -> i64 {
    let i0 = off; let i1 = off + 1; let b0: i64 = if i0 >= 0 && i0 < buf.len { buf[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < buf.len { buf[i1] } else { 0 }; return (b0 << 8) | b1;
}

inline fn push_u16_be(buf: u8[>..]&, v: i64) {
    buf.push(((v >> 8) & 255) as u8);
    buf.push((v & 255) as u8);
}

inline fn valid_precision(p: i64) -> bool {
    return p == 8 || p == 12;
}

inline fn valid_components(c: i64) -> bool {
    return c == 1 || c == 3 || c == 4;
}

inline fn build_jpeg_frame(width: i64, height: i64, precision: i64, comps: i64, progressive: bool, include_eoi: bool) -> u8[>..] {
    var out: u8[>..] = [];
    out.push(255);
    out.push(216);
    out.push(255);
    out.push(if progressive { 194 } else { 192 });
    let seg_len = 8 + comps * 3;
    push_u16_be(out, seg_len);
    out.push((precision % 256) as u8);
    push_u16_be(out, height);
    push_u16_be(out, width);
    out.push((comps % 256) as u8);
    for i in 0..comps {
        out.push((i + 1) as u8);
        out.push(17);
        out.push(0);
    }
    if include_eoi {
        out.push(255);
        out.push(217);
    }
    return out;
}
