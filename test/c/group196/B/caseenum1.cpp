enum E { a, b };
int k(E e) { switch (e) { case a: return 1; case 7: return 2; } return 0; }
enum class F : unsigned char { p, q };
int k2(F e) { switch (e) { case F::p: return 1; case 7: return 2; } return 0; }
enum G : unsigned { g1 };
int k3(int e) { switch (e) { case g1: return 1; case F::q: return 2; } return 0; }
int k4(int e) { switch (e) { case 1.5: return 1; case 2.0: return 2; } return 0; }
int k5(bool e) { switch (e) { case 2: return 1; case 0: return 2; } return 0; }
enum H { h0, h1, h2 };
int k6(H e) { switch (e) { case h0: return 1; case nosuch: return 2; } return 0; }
int k7(H e) { switch (e) { case h0: return 1; case h0: return 2; case h1: return 4; case 1: return 3; case h0: return 7; } return 0; }
int k8(H e) { switch (e) { case h0: return 1; case h1: return 2; } return 0; }
int k9() { switch (3) { case 1L << 33: return 1; case 4: { int q = nosuch2; return q; } } return 0; }
int k10(int n) { switch (n) { case 1: case 1L << 34: case 2: return 3; default: case 1L << 35: return 4; } }
int k11(int n) { switch (n) { case 1: switch (n + 1) { case 2: case 2: return 1; } case 1: return 3; } return 0; }
