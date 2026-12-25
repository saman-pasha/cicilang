template <class T> struct V { V() {} }; template <class T> int a(V<const T &>); template <class T> int b(V<T &>);  template <class T> int c(V<T &&>); template <class T> int d(V<const T>);
int f() { V<int &> y; V<int> z; V<int &&> w; V<const int &> x; return a(y); }
int g() { V<int> z; return b(z); }
int h() { V<int &> z; return c(z); }
int i() { V<int &&> z; return b(z); }
int j() { V<int> z; return d(z); }
int k() { V<int &> z; return d(z); }
template <class T> struct V5 { V5() {} }; template <class T> int p(V5<T *>); template <class T> int q(V5<T *&>); template <class T, class U> int s(V5<U &>, T);
int a1() { V5<int> z; return p(z); }
int b1() { V5<int *> z; return q(z); }
int d1() { V5<char> z; return s(z, 1); }
int e1() { V5<int &> z; return q(z); }
