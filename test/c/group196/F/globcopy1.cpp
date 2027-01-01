struct X { int v; explicit X(int k) : v(k) {} };
template <class T> struct Opt { T t; Opt();
  template <class U = T> explicit Opt(U &&u) : t(static_cast<U &&>(u)) {} };
template <class T> struct Opu { T t; Opu(const char *);
  template <class U = T> explicit Opu(U *u, int k = 0) : t(k) {} };
X x = 5;
Opt<int> b = 4;
Opu<int> c = 4;
