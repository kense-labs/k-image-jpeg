import std;
import image_jpeg from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let widths:    i64[2] = [0, 32];
    let precs:     i64[2] = [8, 10];
    let comps_arr: i64[2] = [2, 3];
    for wi in 0..2 {
        for pi in 0..2 {
            for ci in 0..2 {
                for prog_i in 0..2 {
                    for eoi_i in 0..2 {
                        let w = widths[wi];
                        let h: i64 = 16;
                        let p = precs[pi];
                        let c = comps_arr[ci];
                        let prog = prog_i == 1;
                        let eoi = eoi_i == 1;
                        let buf = image_jpeg::encode_header_fixture(w, h, p, c, prog, eoi);
                        let res = image_jpeg::decode_jpeg(buf[..]);
                        let valid_pc = (p == 8 || p == 12) && (c == 1 || c == 3 || c == 4);
                        let valid_dim = w > 0 && h > 0 && w <= 16384 && h <= 16384;
                        let exp = valid_pc && valid_dim && eoi;
                        let post = if exp {
                            res.rc == 0 && res.width == w && res.height == h && res.pixel_bytes == w * h * c
                        } else {
                            res.rc > 0 && res.pixel_bytes == 0
                        };
                        law(idx, exp, res.ok, post);
                        idx += 1;
                    }
                }
            }
        }
    }
}
