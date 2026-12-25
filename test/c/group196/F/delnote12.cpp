namespace n { struct N { N() = delete; N(int) {} }; template <class T> struct B { T t; }; struct Q : B<N> { int z; }; }
struct O { struct I { const int k; }; I i; };
struct G { n::B<n::N> b; };
void a() { n::Q q; }
void b() { O o; }
void c() { G g; }
void d() { n::B<n::N> *p = new n::B<n::N>(); }
struct D { ~D() = delete; };
struct W { D d; int k; };
struct V { W w; };
void e() { V v{}; }
void f() { V v; }

int main() { return 0; }
