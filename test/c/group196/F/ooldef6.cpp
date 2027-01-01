union U { int i; double d; constexpr U(int k) : i(k) {} constexpr U(const U &) = default; };
constexpr U a(4); constexpr U b = a; static_assert(b.i == 4);
int main() { return b.i - 4; }
