namespace image_jpeg_core;

import std;

fn u16_be(buf: const u8[:], off: i64) -> i64 {
    return (buf[off] as i64) * 256 + (buf[off + 1] as i64);
}

fn push_u16_be(buf: u8[>..]&, v: i64) {
    buf.push(((v / 256) % 256) as u8);
    buf.push((v % 256) as u8);
}

fn valid_precision(p: i64) -> bool {
    return p == 8 || p == 12;
}

fn valid_components(c: i64) -> bool {
    return c == 1 || c == 3 || c == 4;
}

fn build_jpeg_frame(width: i64, height: i64, precision: i64, comps: i64, progressive: bool, include_eoi: bool) -> u8[>..] {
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
