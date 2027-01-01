extern "C" int printf(const char *, ...);
constexpr int four() { return 4; }
int t = 9;
struct S { enum { t = four(), u = t + 3, w }; enum class E { p = four(), q = p * 3, r }; };
template <class T> int f() { enum { t = four(), u = t + sizeof(T) }; return u; }
int main() {
    enum { t = four(), u = t + 3, w };
    auto l = [] { enum { t = four(), u = t * 5 }; return (int)u; };
    printf("%d %d %d %d %d %d %d\n", u, w, S::u, S::w, (int)S::E::r, f<char>(), l());
}
