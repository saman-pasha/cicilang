struct P { int v; }; struct C { int k; explicit operator P() const { return {k + 1}; } };
int main() { C c{4}; P p = c; return p.v; }
template <class T> struct V { T v; template <class U> explicit operator V<U>() const { return V<U>{U(v)}; } };
int g() { V<double> v{2.5}; V<long> k = v; return k.v; }
