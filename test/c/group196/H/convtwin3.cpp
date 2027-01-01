// a built-in subscript through a conversion function: its index, its pointer, both
#include <cstdio>
struct I { operator int() const { return 2; } }; enum E { two = 2 }; struct N { operator E() const { return two; } };
struct A { int v[4]; operator int *() { return v; } operator const int *() const { return v; } };
int main() {
    int a[4] = {1, 2, 3, 4}; int *p = a; I i; N n; A x{{5, 6, 7, 8}}; const A c{{9, 10, 11, 12}};
    std::printf("%d %d %d %d %d %d\n", a[i], p[i], a[n], x[1], x[i], c[i]); x[i] = 70; a[i] += 1; std::printf("%d %d\n", x.v[2], a[2]); return 0;
}
