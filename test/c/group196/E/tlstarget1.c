_Thread_local int t = 3;
extern __thread int e2, *e3;
struct S { int a; };
int f(void) {
  static __thread int u;
  extern _Thread_local int e;
  static int plain;
  return t + u + e + plain;
}
