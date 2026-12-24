// arrays, captures and closures in a template's member (1.6.214)
template<class T, int N> struct X {
  int d;
  int m(int p, int *q) {
    int a[2] = 1;
    int b[2] = p;
    T c[2] = {T(1)};
    int e[N] = {1};
    int k = [&nosuch] { return 1; }();
    int g = [&p, q] { return p; }();
    auto h = [this] { return d; };
    auto h2 = [=, *this] { return d + p; };
    const char s[] = "abc";
    return 0;
  }
  template<class... A> int v(A... as) { return [&as...] { return 1; }() + [as...] { return 2; }(); }
};
int gg;
template<class T> int f(T t) { auto l = [gg] { return 1; }; auto l2 = [t] { return t; }; return l() + l2(); }
int u(X<int, 2> &x) { return x.m(1, 0) + x.v(1, 2) + f(3); }
