// enumerators at file scope
extern "C" int printf(const char *, ...);
struct S { enum { B = 5 }; }; enum K { q = 6 };
const int &g = S::B; const K &h = q; const int &i = q;
int main() { const int &a = S::B; const K &k = q; const int &j = q; const double &d = q; printf("%d %d %d %d %g %d %d\n", a, k, j, g, d, h, i); }
