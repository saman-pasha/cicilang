extern "C" int printf(const char *, ...);
thread_local int tv = 3; int o = 1; int &r = o; enum { EN = 3 }; namespace n { enum E { X = 4 }; enum class K { X2 = 6 }; const char *s = "ns"; int arr[2][2] = {{1, 2}, {3, 4}}; void (*fp)(int); struct D { int v; D(int k) : v(k) {} ~D() { printf("~%d ", v); } } d(8); }
void h(int s) { printf("h%d ", s); } int by(int &x) { return ++x; }
struct Fo { int operator()(int k) { return k * 3; } } fo; int en1() { enum { zz = 4 }; return zz; } int zz = 70; int zt() { int zz = 1; Fo fo; return ::zz + zz + ::fo(2) + en1(); }
int main() { int tv = 9, r = 7, EN = 8, X = 1; const char *s = "loc"; int arr = 5; int fp = 2; int d = 3; ::tv++; ::r += 4; n::fp = h; n::fp(fp); n::arr[1][0] = 30; int t = 0; for (auto &q : n::arr) for (int x : q) t += x; printf("%d %d %d %d %d %d %d %s %s\n", ::tv, tv, ::r, o, r, ::EN + EN, n::X + X, n::s, s); printf("%d ", zt()); printf("%d %d %d %d %d\n", t + arr, by(n::d.v), d, (int)n::K::X2, n::arr[0][1]); }
enum class Sc { a = 6 }; enum class Sb : unsigned char { a = 7 }; enum Un { ua = 5 }; struct Cl { static int cs; enum { ce = 2 }; }; int Cl::cs = 9; namespace n { struct In { static int cs; }; int In::cs = 12; enum Ne { ne = 13 }; inline namespace v1 { int iv = 14; } }
int paths() { int a = 1, ua = 2, cs = 3, ce = 4, ne = 5, iv = 6; Sb b = Sb::a; Sc c = Sc::a; return printf("%d %d %d %d %d %d %d %d %d\n", (int)b, (int)c, Un::ua, Cl::cs, Cl::ce, n::In::cs, n::Ne::ne + n::ne, n::iv + n::v1::iv, a + ua + cs + ce + ne + iv); }
static int pp = paths();
