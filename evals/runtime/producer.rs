fn main() {
    let (a, b, c) = (1e16_f64, -1e16_f64, 1.0_f64);
    println!("{{\"candidate\":3,\"increment\":{},\"reassociated\":[{},{}]}}",
             255_u8.wrapping_add(1), (a + b) + c, a + (b + c));
}
