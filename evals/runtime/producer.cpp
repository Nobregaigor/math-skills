#include <cstdint>
#include <iostream>

int main() {
    volatile double a = 1e16, b = -1e16, c = 1.0;
    const auto increment = static_cast<std::uint8_t>(255 + 1);
    std::cout << "{\"candidate\":3,\"increment\":" << static_cast<unsigned>(increment)
              << ",\"reassociated\":[" << (a + b) + c << "," << a + (b + c) << "]}\n";
}
