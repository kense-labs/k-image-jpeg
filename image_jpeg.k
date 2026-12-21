namespace image_jpeg;

import std;
import .internal.image_jpeg_core;

struct JpegInfo {
    ok:          bool = false,
    rc:          i64  = 0,
    width:       i64  = 0,
    height:      i64  = 0,
    precision:   i64  = 0,
    components:  i64  = 0,
    progressive: bool = false,
    stride:      i64  = 0,
    pixel_bytes: i64  = 0,
}

inline fn jpeg_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_soi_marker"; }
    if rc == 2 { return "truncated_or_missing_sof"; }
    if rc == 3 { return "unsupported_precision_or_components"; }
    if rc == 4 { return "invalid_dimensions"; }
    if rc == 5 { return "missing_eoi_marker"; }
    return "unknown_error";
}

inline fn encode_header_fixture(width: i64, height: i64, precision: i64, comps: i64, progressive: bool, include_eoi: bool) -> u8[>..] {
    return image_jpeg_core::build_jpeg_frame(width, height, precision, comps, progressive, include_eoi);
}

inline fn decode_jpeg(data: const u8[:]) -> JpegInfo {
    if data.len < 4 || data[0] != 255 || data[1] != 216 {
        return JpegInfo { ok: false, rc: 1, .. };
    }
    var pos: i64 = 2;
    var found_sof = false;
    var found_eoi = false;
    var width:     i64 = 0;
    var height:    i64 = 0;
    var precision: i64 = 0;
    var comps:     i64 = 0;
    var progressive = false;

    while pos >= 0 && pos < data.len && pos + 1 < data.len {
        let p1 = pos + 1;
        if data[pos] != 255 {
            return JpegInfo { ok: false, rc: 2, .. };
        }
        let marker = (if p1 >= 0 && p1 < data.len { data[p1] } else { 0 }) as i64;
        pos += 2;
        if marker == 217 {
            found_eoi = true;
            break;
        }
        if pos + 2 > data.len {
            return JpegInfo { ok: false, rc: 2, .. };
        }
        let seg_len = image_jpeg_core::u16_be(data, pos);
        if seg_len < 2 || pos + seg_len > data.len {
            return JpegInfo { ok: false, rc: 2, .. };
        }
        if marker == 192 || marker == 194 {
            if seg_len < 8 {
                return JpegInfo { ok: false, rc: 2, .. };
            }
            let p2 = pos + 2;
            let p7 = pos + 7;
            precision = (if p2 >= 0 && p2 < data.len { data[p2] } else { 0 }) as i64;
            height = image_jpeg_core::u16_be(data, pos + 3);
            width = image_jpeg_core::u16_be(data, pos + 5);
            comps = (if p7 >= 0 && p7 < data.len { data[p7] } else { 0 }) as i64;
            progressive = marker == 194;
            found_sof = true;
        }
        pos += seg_len;
    }

    if !found_sof {
        return JpegInfo { ok: false, rc: 2, .. };
    }
    if !image_jpeg_core::valid_precision(precision) || !image_jpeg_core::valid_components(comps) {
        return JpegInfo { ok: false, rc: 3, .. };
    }
    if width <= 0 || height <= 0 || width > 16384 || height > 16384 {
        return JpegInfo { ok: false, rc: 4, .. };
    }
    if !found_eoi {
        return JpegInfo { ok: false, rc: 5, .. };
    }
    let bpc = if precision > 8 { 2 } else { 1 };
    let stride = width * comps * bpc;
    return JpegInfo {
        ok:          true,
        rc:          0,
        width:       width,
        height:      height,
        precision:   precision,
        components:  comps,
        progressive: progressive,
        stride:      stride,
        pixel_bytes: stride * height,
    };
}
