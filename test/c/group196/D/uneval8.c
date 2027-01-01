int g(int i) {
  int a[sizeof(i++)];
  static int k = sizeof(i++);
  a[0] = k;
  return a[0];
}
int q; int z = sizeof(q++);
struct T { int m[sizeof(q++)]; int b : sizeof(q++); };
int fz[sizeof(q++)];
enum { E = sizeof(q++) };
_Static_assert(sizeof(q++) == 4, "");
