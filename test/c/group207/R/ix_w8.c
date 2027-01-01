struct E { }; struct S { struct E e; int d; };
struct S s = { 1 };
struct S t = { { }, 1 };
struct E ev;
union U { struct E e; int i; } gu = { 1 };
int f(void) {
  struct S l = { 2 };
  struct S m = { ev, 2 };
  union U u = { 1 };
  struct S n = { .d = 3 };
  struct S o = (struct S){ 4 };
  struct E r[2] = { 1, { } };
  static struct S v = { 1 };
  return l.d + n.d;
}
