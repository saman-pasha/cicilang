struct V { int k = 3; template <class S> int f(this S &&s) { return s.k; } template <class S> int g(this const S &s, int b) { return s.k + b; } int h(this auto &s) { return s.k; } };
int main() { const V v; V w; return v.f() * 100 + w.f() * 10 + v.g(1) + v.h(); }
