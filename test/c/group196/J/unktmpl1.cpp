int nosuch<int>::g() { return 1; }
nosuch1<int> a1 = 1;
const nosuch2<int> &a2 = a1;
nosuch3<int> *a3;
nosuch4<int>::T a4;
nosuch5<int> f1(int b);
int f2(nosuch6<int> b);
struct S1 { nosuch7<int> a; int f(const nosuch8<int> &b) { return zz1; } };
typedef nosuch9<int> Q;
int f3() {
    nosuch10<int> v;
    nosuch11<int> *p;
    const nosuch12<int> &r = 1;
    nosuch13<int, int> m;
    return zz2;
}
template<class T> nosuch14<T> f4(T a) { return a; }
template<class T> struct S2 { nosuch15<T> a; nosuch16<T> g(nosuch17<T>); };
S2<int> s2;
int f5() { return a1 + zz3; }
