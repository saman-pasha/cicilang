// A USER'S CONSTRUCTOR OVER INDIRECT VIRTUAL BASES, EACH PART THAT IT LEAVES OUT (1.6.219)
struct V { V(int); };
struct W { W(char *); };
struct B : virtual V, virtual W { B() : V(1), W(0) {} };
struct A : B { int m; A() : m(1) {} A(int) : V(2), m(2) {} A(char) : V(2), W(0) {} };
struct D : A { D() {} };
struct M { M(int); };
struct F : B { M q; F() {} };
struct P { private: P(); friend struct Q; public: P(int); };
struct Q : virtual P { Q() {} };
struct R : Q { R() {} };
int main() { return 0; }
