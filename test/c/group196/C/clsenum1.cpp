extern "C" int printf(const char *, ...);
enum { a = 1, b = 2 }; struct K { enum { a = 10, b, c = a + b, d = sizeof(int) + c }; enum E { x = 5, y }; static const int z = 40; enum { w = z + 1 }; struct In { enum { a = 100 }; }; }; namespace n { enum { a = 7 }; struct Q { enum { a = 70 }; }; }
enum { p = K::a, q = K::b, r = K::c, s = K::d, t = K::x, u = K::w, v = K::In::a, m = n::a, o = n::Q::a }; int arr[K::b]; template <int N = K::a> struct T { static int f() { return N; } };
int main() { printf("%d %d %d %d %d %d %d %d %d %d\n", p, q, r, s, t, u, v, m, o, 6); printf("%d %d %d %d\n", (int)(sizeof arr / sizeof *arr), T<>::f(), a, b); }
