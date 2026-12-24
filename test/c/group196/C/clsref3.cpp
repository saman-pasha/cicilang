struct S { int *p; S(int); S(const S &); ~S(); }; struct U { int a; }; struct D : S { D(); }; struct V { int a; V(int); }; struct Ag { int a, b; };
void tr(S &); void tv(V &); void tu(U &); void tg(Ag &); struct K { void m(S &); void m2(U &); K(S &); K(int); };
void f(K k) { tr(D()); 
 tv(V(1)); 
 tu(U()); 
 tu(U{1}); 
 tg(Ag{1, 2}); 
 k.m(S(1)); 
 k.m2(U{2}); 
 K k2(S(1)); 
 K k3 = K(S(1)); }
