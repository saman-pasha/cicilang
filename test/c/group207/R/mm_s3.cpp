struct B { int v; B &operator=(const B &o) { v = o.v + 100; return *this; } }; struct D : B { int m; }; struct F : D { using D::operator=; int q; F &operator=(int k) { q = k; return *this; } };
int main() { D a, b; a.operator=(b); F f, g; f.operator=(g); f.operator=(8); f.operator=(b); return 0; }
