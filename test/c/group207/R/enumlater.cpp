constexpr int four() { return 4; }
int g(int a) { return a; }
struct S { enum { t = four(), u = t + g(1) }; };
int main() {
    enum { a = four(), b = 8 / (a - 4) };
    { enum E : short { p = four(), q = p + g(1), r }; }
    enum class K { p = four(), q = p * 3, r };
    return b + (int)K::r;
}
