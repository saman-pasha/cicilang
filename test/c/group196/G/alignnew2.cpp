// each over-aligned new and delete below macOS 10.13 has clang++'s word and its note
#include <new>
struct alignas(64) A { int a[16]; };
void f() { A *p = new A; delete p; }
void g() {
  A *q = new A[3];
  q[0].a[0] = 1;
  delete[] q;
}
int h() {
  int *plain = new int(3); int k = *plain; delete plain;
  A *r = new A{{1, 2}};
  k += r->a[1];
  delete r;
  return k;
}
void n() { A *p = new (std::nothrow) A; delete p; }
