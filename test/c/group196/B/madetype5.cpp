typedef long L; typedef int I; typedef short H; typedef double D; typedef unsigned long UL; typedef const L CL;
typedef const long CLL; struct S { int a; }; S s;
void f(L x, I i, H h, D d, UL u, CL c, long k, int n, float g) {
  (x * 2) + s; (2 * x) + s; (x + k) + s; (x + x) + s; (i * 2) + s; (i * i) + s; (h * h) + s; (d * 2) + s; (d * g) + s; (d * d) + s;
  (x + u) + s; (u + x) + s; (c * 2) + s; (c * x) + s; (x << 3) + s; (3 << x) + s; -x + s; ~x + s; -i + s; -h + s; +i + s;
  (n ? x : x) + s; (n ? x : k) + s; (n ? x : 3) + s; (n, x) + s; (x = 3) + s; (x += 3) + s; x++ + s; ++x + s; (x) + s; !x + s; (x == 3) + s;
  (sizeof(int) + 1) + s; (sizeof(int) + sizeof(int)) + s; (sizeof(int) + u) + s; (sizeof(int) + k) + s; sizeof(int) * 1.0 + s; (n + sizeof(int)) + s; (sizeof(int) - x) + s;
  *(x * 2); (x * 2)(3); (x * 2).a; s = x * 2; int *p = x * 2; p = x * 2; p == x * 2;
}
