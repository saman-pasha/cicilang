// definitions out of their class, each an error, and the build goes on (1.6.196)
struct D { int k; void f(int); static int s; };
int D::count = 0;
void D::g() {}
void D::f(int, int) {}
int D::s = 1;
int h(int i) { return i + zz; }
int main() { D d; d.q = 1; return h(1); }
