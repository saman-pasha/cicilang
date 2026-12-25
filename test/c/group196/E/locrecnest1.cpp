template <class T> struct G { struct In { T w; };
  int f() { struct A { In i; }; A a{{3}}; return a.i.w; } };
struct H { struct In { int w; };
  int f() { struct A { In i; }; A a{{3}}; return a.i.w; } };
int main() { return G<int>().f() + H().f(); }
