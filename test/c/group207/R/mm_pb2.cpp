typedef long long num; typedef int *ip; struct S { long long o; explicit operator long long() const; }; struct N { int k; }; struct Am { operator int() const; operator long() const; };
struct K { K(int); int v; }; struct Two { operator short() const; operator char() const; };
void f(S s, N n, Am a, K k, Two t) { (void)num(n);
  (void)ip(n);
  (void)num(k);
  (void)num(t);
  typedef double dd; (void)dd(n);
  long w(t); }
struct E { explicit operator bool() const; operator char() const; }; int g(E e) { return e + (int)e; }
struct F { explicit operator long() const; operator int() const; operator short() const; }; long h(F e) { unsigned c(e); return c; }
struct G { explicit operator long() const; }; long h(G e) { return num(e); }
