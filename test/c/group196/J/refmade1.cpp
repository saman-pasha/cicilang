#include <stdio.h>
int made, gone;
struct K { int v; K(int x) : v(x + 100) { ++made; } ~K() { ++gone; } };
struct Kc { int v; operator K() const { return K(v); } };
struct B { int q; }; struct Dk : B { K k; Dk() : k(3) {} };
int gx = 7; const K &gr = gx;
int tk(const K &k) { return k.v; }
int main() { int arr[3] = {1, 2, 3}, x = 4, *p = &x; const int cx = 5; Kc c = {6}; struct { int m; } o = {8}; double d = 9.5; short sh = 3; int &rx = x;
 { const K &k = arr[1]; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = x; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = *p; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = cx; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = c; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = o.m; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = d; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = sh; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = rx; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { K &&k = x; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = 5; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k(x); printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k{x}; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { const K &k = x + 1; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 { static const K &k = x; printf("%d ", k.v); } printf("%d %d\n", made, gone);
 printf("%d %d %d\n", tk(x), tk(arr[0]), gr.v); printf("%d %d\n", made, gone);
 return 0; }
