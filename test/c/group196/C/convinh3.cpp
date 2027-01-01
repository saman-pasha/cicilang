struct S { int v; };
struct B { operator S() const { return S{5}; } };
struct D : B { int q; }; struct D2 : D { };
int main() { B b; D d; D2 e;
 S s1(b);
 S s2(d);
 S s3(e);
 S *p = new S(e); int r = p->v; delete p;
 return -30 + s1.v + s2.v + s3.v + S(e).v + static_cast<S>(d).v + r; }
