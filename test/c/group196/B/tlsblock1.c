int f(void) {
  _Thread_local int k;
  static _Thread_local int k2;
  extern _Thread_local int k3;
  __thread int k4;
  return k;
}
_Thread_local int z = 3;
int g(_Thread_local int x) { return x; }
struct S { _Thread_local int m; };
