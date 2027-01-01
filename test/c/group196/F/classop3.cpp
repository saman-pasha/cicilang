struct C { C(); C &operator+=(const C &); C &operator=(const C &); C &operator++(); C &operator=(int); int a; };
struct D { int a; };
struct E1 { E1(); };
void f(C c, const C cc, const D dd, D d, const E1 ee, E1 e, const C &rc) {
    cc += c;
    ++cc;
    cc = c;
    cc = 1;
    dd = d;
    ee = e;
    rc = c;
    rc += c;
    cc.a = 1;
    dd.a = 1;
    e = 1;
    c = "x";
    c && c;
    c || 1;
    1 && e;
    c && 1;
}
