typedef long L;
typedef L *LP;
struct S { typedef long *pointer; using vt = long; pointer get(); vt *data(); static pointer mk(); pointer f; vt one(); LP lp(); L *l1(); struct In { int a; }; In *in(); };
LP fr(); L *fr2(); S::pointer fr3(); S::vt fr4();
int main() {
    int a[4]; int *p = a + 2; S s; S::pointer x = 0; S::vt *y = 0;
    bool b1 = p == s.get();
    bool b2 = p == s.data();
    bool b3 = p == S::mk();
    bool b4 = p == s.f;
    bool b5 = p == s.one();
    bool b6 = p == s.lp();
    bool b7 = p == s.l1();
    bool b8 = p == fr();
    bool b9 = p == fr2();
    bool c1 = p == fr3();
    bool c2 = p == fr4();
    bool c3 = p == x;
    bool c4 = p == y;
    bool c5 = p == s.in();
    int *q = s.get();
    int *r = fr3();
}
