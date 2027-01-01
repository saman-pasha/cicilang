constexpr unsigned a = 1u << 31, b = 4294967295u + 1; constexpr int c = 1 ? 3 : (2147483647 + 1); constexpr int d = 1 << 31; static_assert(d < 0); enum { E = 0 && (1 << 33) };
int main() { return a + b + c + E; }
