extern "C" int printf(const char *, ...);
struct Al { long c; }; struct K { enum { e = 8 }; int a[e]; int f() { return e; } }; enum { e = 2 }; struct L { enum { e = sizeof(Al) * 2, g = e + 1 }; int b[e]; enum { h = K::e }; }; int arr[e];
int main() { printf("%d %d %d %d %d %d %d\n", e, (int)sizeof(K), (int)sizeof(L), K().f(), L::g, L::h, (int)sizeof arr); switch (2) { case e: printf("two\n"); } }
