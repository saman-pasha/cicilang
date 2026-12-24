struct S { int *p; S(int); S(const S &); ~S(); }; struct U { int a; };
struct K1 { K1(S &); }; struct K2 { K2(U &); int z; }; struct K3 { K3(int &); }; struct K4 { K4(S &); K4(U &); K4(int, int); };
const S cs(1); const U cu = {1}; const int ci = 1; U u; S s(2); int i;
void f() { K1 a(cs);
 K1 b(S(1));
 K2 c(cu);
 K2 d(U{1});
 K3 e(ci);
 K3 g(3);
 K4 h(cs);
 K4 j(cu);
 K1 k = K1(cs);
 new K1(cs);
 K1 l{cs};
 K1 ok1(s); K2 ok2(u); K3 ok3(i); K4 ok4(s), ok5(u), ok6(1, 2); K1 ok7 = s; K2 ok8{u};
}
