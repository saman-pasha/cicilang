// a default member initializer's braces around a plain record's items (1.6.218)
struct P { int q; };
union U { int a; float f; };
struct C { P s{0}; P t = {1}; U u{3}; P v{ P{2} }; int *p{0}; C() { } };
C c;
struct D { P w = 0; D() { } };
