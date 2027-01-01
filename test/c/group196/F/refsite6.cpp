struct A { int a; }; struct F { A operator()(int); A &operator()(long); A operator[](int); A &operator[](long); }; F f;
struct H { A &r; H() : r(f(1)) {} }; struct H2 { A &r; H2() : r(f[1]) {} }; struct H3 { A &r = f(1); H3() {} };
A operator+(A, int); A &operator+(A, long); A ga; struct H4 { A &r; H4() : r(ga + 1) {} };
int main() { return 0; }
