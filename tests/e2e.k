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
    print("E2E OK");
}
