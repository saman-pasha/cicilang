struct P { int v; template<class U, int N = 3> P(U u) {
  int unused;
  u.zz(); } };
namespace n { template <class T> struct Q { T t; template <class U> Q(U u, T k)
  { T j = u; } }; }
int main(){ P p(3);
  n::Q<int *> q(2.5, nullptr); return p.v; }
