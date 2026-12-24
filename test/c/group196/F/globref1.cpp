// references at file scope and in a class made of a braced item (1.6.214)
extern "C" int printf(const char *, ...);
int g = 4; int &a{g}; const int &b{7}; int &&c{8}; const long &d{g}; static int &e{a}; int *const &p{&g}; namespace n { int &q{g}; } struct S { static inline int &m{g}; static constexpr const int &k{g}; }; enum E { X = 3 }; const E &x{X}; char s[3] = "ab"; char (&t)[3]{s};
int main() { a++; c++; static int &l{g}; int &z{g}; l++; z++; printf("%d %d %d %ld %d %d %d %d %d %d %s\n", a, b, c, d, e, *p, n::q, S::m, S::k, x, t); }
