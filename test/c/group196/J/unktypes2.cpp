nosuch &b1 = 1;
nosuch2 &&b2 = 1;
const nosuch3 &b3 = 1;
nosuch4 (*fp)(int);
void f1(nosuch5 &a);
void f2(const nosuch6 &a, nosuch7 &&b, nosuch8 *c, nosuch9 d[]) { a.b; zz1; }
struct S1 {
    nosuch10 &a;
    const nosuch11 &b;
    nosuch12 &f();
    int g() { return zz2; }
};
int f3() { nosuch13 &a = zz0; return zz3; }
int f4() { const nosuch14 *c; const nosuch15 &a = 1; return zz4; }
int f5() { nosuch16 *c; return zz5; }
template<class T> nosuch17 &f6(T a);
template<class T> void f7(T a, const nosuch18 &b) { zz6; }
int f8() {
    try { zz7; }
    catch (nosuch19 &e) { yy1; e.x; }
    catch (const nosuch20 &) { xx1; }
    auto l = [](nosuch21 a,
                nosuch22 b) {
        zz8;
        return b;
    };
    return l(1, 2);
}
int f9(nosuch23 a) { yy2(a); a.b; a->c; a(1); return a + zz9; }
nosuch24 a1 = zz10;
int f10() { nosuch25 a = zz11; return a1 + zz12; }
nosuch26 g1() { return 1; }
int f11() { g1(); int x = g1(); x = g1() + zz13; return g1(); }
enum E1 : nosuch27 { e1 };
int f12() { enum E2 : nosuch28 { e2 }; return e1 + e2 + zz14; }
using T1 = nosuch29;
T1 a2;
typedef nosuch30 T2;
T2 a3;
int f13(T2 b) { T2 c; return zz15; }
int f14() { nosuch31{1}; auto a = nosuch32{1, 2}; return a + zz16; }
