struct K0 { K0(int); };
struct K { int operator()(int a) { return a; } int operator()(int *) { return 1; } };
int f1() { return K0(1)() + zz1; }
int f2() { return K()(1, 2, 3); }
int f3() { return [](int a) { return a; }(); }
int f4() { return [](int a, int b) { return a + b; }(1); }
template<class T> int tf(T a);
int f5() { return tf<nosuch>(1) + zz2; }
int *f6() { return new int(1, 2); }
int g1 = 1.5 % 2;
int g2 = zz3 + zz4;
int gf(int, int);
int g3 = gf(1);
struct S { int a; nosuch1 operator+(nosuch2); ~S(); int f() { return zz5; } };
nosuch3 operator-(S a, S b) { return zz6; }
nosuch4 operator*(S a, S b);
template<class T> int tb(int a, T b) {
    nosuch5 c;
    nosuch6 *d = 0;
    const nosuch7 &e = a;
    T f;
    if (a) { nosuch8 g; }
    return zz7;
}
template<class T> struct W {
    T a; typedef int I; struct N { };
    int f() { I i; N n; T t; W w; W<int> v; nosuch9 b; return zz8; }
};
