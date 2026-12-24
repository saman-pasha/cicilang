class K { K(int); public: K(double, int); K(); int s; void m(K); };
class M { M(int k); public: M(const M &o); M(int, int = 3); };
int a1() { K k(1, 2); return k.s; }
int a2() { K k(1); return k.s; }
int a3() { K k = 1; return k.s; }
int a4() { K k{1}; return k.s; }
int a5() { return K(1).s; }
int a6() { K *k = new K(1); delete k; return 0; }
int a7(K k) { k.m(1); return 0; }
K a8() { return 1; }
K a9() { return K(1); }
int b1(M &m) { M n(m); return 0; }
int b2() { M n(1, 2); return 0; }
struct N { K k; N() : k(1) {} };
struct O : K { O() : K(1) {} };
int b3() { static K k(1); return 0; }
K g(1);
