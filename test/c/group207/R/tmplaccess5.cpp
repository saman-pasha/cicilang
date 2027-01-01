// ... in a constructor's, a destructor's and a nested class's text, a default member initializer, a static data member's definition and a linkage specification.
extern "C" int printf(const char *, ...);
namespace a8 {
class G { int g = 6; static int s; public: G() {} template <class T> friend class W; template <class T> friend int xc(const G &, T); };
int G::s = 9; int last = 0;
template <class T> class W { public: int v = 1; int d = G().g; static int st;
  W(const G &x) { int k = x.g; last += k; }
  ~W() { G t; int q = t.g; last += q * 10; }
  struct N { int n(const G &x) { return x.g; } };
  template <class U> int m(const G &x, U) { return x.g + 1; }
  static int sm() { return G::s; }
};
template <class T> int W<T>::st = G().g + G::s;
extern "C++" { template <class T> int xc(const G &x, T) { return x.g; } }
int run() { G g; { W<int> w(g); last += w.d + w.m(g, 2) + W<int>::N().n(g) + W<int>::sm() + W<int>::st + xc(g, 1); } return last; }
}
int main() { printf("%d\n", a8::run()); return 0; }
