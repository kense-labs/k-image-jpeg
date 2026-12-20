import std;
import image_jpeg from "..";

fn main() {
    let raw = image_jpeg::encode_header_fixture(64, 32, 8, 3, false, true);
    let r = image_jpeg::decode_jpeg(raw[..]);
    assert(r.ok && r.rc == 0 && r.width == 64 && r.height == 32 && r.stride == 192 && r.pixel_bytes == 6144);

    let bad = image_jpeg::encode_header_fixture(0, 16, 8, 3, false, true);
    let e = image_jpeg::decode_jpeg(bad[..]);
    assert(!e.ok && e.rc == 4);
    assert(image_jpeg::jpeg_diagnostic(e.rc) == "invalid_dimensions");

    let prog = image_jpeg::encode_header_fixture(16, 16, 12, 1, true, true);
    let p = image_jpeg::decode_jpeg(prog[..]);
    assert(p.ok && p.progressive && p.stride == 32 && p.pixel_bytes == 512);
    assert(image_jpeg::jpeg_diagnostic(0) == "ok");
    assert(image_jpeg::jpeg_diagnostic(1) == "invalid_soi_marker");
    assert(image_jpeg::jpeg_diagnostic(2) == "truncated_or_missing_sof");
    assert(image_jpeg::jpeg_diagnostic(3) == "unsupported_precision_or_components");
    assert(image_jpeg::jpeg_diagnostic(4) == "invalid_dimensions");
    assert(image_jpeg::jpeg_diagnostic(5) == "missing_eoi_marker");
    assert(image_jpeg::jpeg_diagnostic(99) == "unknown_error");
    let cov_r_1 = image_jpeg::decode_jpeg("");
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    let cov_ns = [255 as u8, 216 as u8, 0 as u8, 0 as u8];
    let cov_e1 = image_jpeg::decode_jpeg(cov_ns[..]);
    assert(!cov_e1.ok && cov_e1.rc == 2);
    let cov_tr = [255 as u8, 216 as u8, 255 as u8, 192 as u8, 0 as u8];
    let cov_e2 = image_jpeg::decode_jpeg(cov_tr[..]);
    assert(!cov_e2.ok && cov_e2.rc == 2);
    let cov_sl = [255 as u8, 216 as u8, 255 as u8, 192 as u8, 0 as u8, 1 as u8];
    let cov_e3 = image_jpeg::decode_jpeg(cov_sl[..]);
    assert(!cov_e3.ok && cov_e3.rc == 2);
    let cov_ss = [255 as u8, 216 as u8, 255 as u8, 192 as u8, 0 as u8, 4 as u8, 0 as u8, 0 as u8];
    let cov_e4 = image_jpeg::decode_jpeg(cov_ss[..]);
    assert(!cov_e4.ok && cov_e4.rc == 2);
    let cov_nf = [255 as u8, 216 as u8, 255 as u8, 217 as u8];
    let cov_e5 = image_jpeg::decode_jpeg(cov_nf[..]);
    assert(!cov_e5.ok && cov_e5.rc == 2);
    let cov_bp = image_jpeg::encode_header_fixture(16, 16, 10, 3, false, true);
    let cov_e6 = image_jpeg::decode_jpeg(cov_bp[..]);
    assert(!cov_e6.ok && cov_e6.rc == 3);
    let cov_ne = image_jpeg::encode_header_fixture(16, 16, 8, 3, false, false);
    let cov_e7 = image_jpeg::decode_jpeg(cov_ne[..]);
    assert(!cov_e7.ok && cov_e7.rc == 5);
    print("E2E OK");
}
