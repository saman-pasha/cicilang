namespace n { struct A { int v; }; int operator+(A a, auto b) { return a.v + (int)b; } bool operator==(A a, const auto &b) { return a.v == (int)b; } auto operator-(const auto &a, A b) { return a - b.v; } }
struct B { int v; friend int operator*(B a, auto b) { return a.v * (int)b; } friend bool operator<(auto a, B b) { return a < b.v; } }; template <class T> struct C { T v; friend int operator%(C a, auto b) { return (int)a.v % (int)b; } template <class U> friend U operator|(C a, U b) { return (int)a.v | b; } };
extern "C" int printf(const char *, ...); int operator^(B a, auto b); 
namespace p1 { struct B { int v; }; template <class T> int operator^(B a, T b); int run() { B b{4}; return b ^ 2; } template <class T> int operator^(B a, T b) { return a.v ^ b; } }
namespace p2 { struct B { int v; }; int f(B a, auto b); int run() { B b{4}; return f(b, 2); } int f(B a, auto b) { return a.v ^ b; } }
namespace p3 { struct S1 { int v1; }; int operator+(S1 a1, auto b1) { return a1.v1 + b1; } template <class T1> int operator-(S1 a1, T1 t1) { return a1.v1 - t1; } auto operator*(const auto &a1, S1 b1) { return S1{(int)a1 * b1.v1}; } int run() { S1 s1{3}; return s1 + 4 + (s1 + 'a' - 97) + (s1 - 1) * 10 + (2 * s1).v1 * 100 - 500; } }
int main() { n::A a{3}; B b{4}; C<long> c{9}; printf("%d %d %d %d\n", a + 2.5, (int)(a == 3), (int)(a != 3), (int)(3 == a)); printf("%d %d %d %d\n", 10 - a, b * 'a', (int)(3 < b), (int)(5L < b)); printf("%d %ld %d\n", c % 5, c | 6L, b ^ 2); printf("%d %d %d\n", p1::run(), p2::run(), p3::run()); return 0; }
int operator^(B a, auto b) { return a.v ^ b; }
