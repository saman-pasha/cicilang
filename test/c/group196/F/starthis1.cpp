struct C { int v; int a[2]; struct I { int z; } i; void f() const { (*this).v = 1; }
 void g() const { this->v = 1; }
 void h() const { (*this).a[0] = 1; (*this).i.z = 2; ++(*this).v; }
 void k() const { i.z = 1; a[1]--; this->i.z = 3; } };
int main() { return 0; }
