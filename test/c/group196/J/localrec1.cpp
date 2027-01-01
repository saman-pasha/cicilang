// a block's plain records whose members' types nothing declares: each member's error, and the record stands
struct Ok { int v; }; template<class T> struct Bx { T t; };
int f(int k) {
  struct Q { nosuch a; int b;
    nosuch2 *c; };
  Q q;
  struct { nosuch3 z; } r;
  typedef struct { nosuch4 y; } T4;
  struct Good { Ok o; Good *n; Bx<int> x; struct In { int i; } in; In *p; union { int u1; float u2; }; enum E { A } e; decltype(k) d; } g;
  union U { nosuch5 l; int m; };
  struct S5 { int m1; nosuch6 g(); };
  if (k) { struct W { struct V { nosuch7 vv; } v; }; }
  return g.d + q.b;
}
template<class T> int h(T t) { struct L { T a; Ok b; typename Bx<T>::nope *c; }; L l; return sizeof l; }
