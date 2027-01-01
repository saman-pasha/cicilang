struct S { int *p; S(int); S(const S &); ~S(); }; struct K1 { K1(S &); K1(int, int); }; const S cs(1); K1 *q;
void g(K1);
void f() { K1 k = K1(cs);
 q = new K1(cs);
 q = new K1{cs};
 K1 l{cs};
 g(K1(cs));
 K1 m = {cs};
 (K1)cs;
 static_cast<K1>(cs);
 K1{cs};
 q = new K1;
}
