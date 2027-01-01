struct N { N() = delete; N(int, int) {} void m() = delete; }; void f(int) = delete; void f(long);
void a() { N n; }
void b() { new N(); }
void c() { f(3); }
void d(N &n) { n.m(); }
template <class T> T *mk() { return new T(); } void e() { mk<N>(); }
