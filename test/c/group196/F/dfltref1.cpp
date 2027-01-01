int gi;
struct S {
    S(int &r = 5) {}
    int f(int &r = 5) { return r; }
    int f2(double &r = gi);
    static int g(int &&r = gi) { return r; }
};
int fr(int &r = 5) { return r; }
int S::f2(double &r) { return 0; }
template <class T> struct U { int f(T &r = 5) { return r; } int ff(int &r = 5) { return r; } };
int main() { int i = 0; S s(i); U<int> u; u.f(i); u.ff(i); return s.f(i) - 1; }
