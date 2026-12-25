struct B { int v; B &operator=(const B &o) { v = o.v + 100; return *this; } }; struct D : B { int m; }; struct F : D { using D::operator=; int q; F &operator=(int k) { q = k; return *this; } };
int main() { D a; F f; f.D::operator=(a); return 0; }
