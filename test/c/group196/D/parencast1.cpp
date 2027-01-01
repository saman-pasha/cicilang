struct It { int *p; }; struct I2 { int a; int b; }; struct Mt { int a; int m() { return a; } }; struct Em {}; union Un { int a; float f; };
namespace n { struct N { int z; }; } typedef I2 T2; struct Dv : I2 { int c; };
void f(int *e, It s, Mt m, I2 i) { It(e + 0); (void)I2(1, 2); (void)Mt(3); (void)Em(1); (void)Un(1); (void)n::N(2); (void)T2(5); (void)It(s); (void)Mt(m); (void)I2(); (void)Mt(); (void)Dv(i); }
void g(int k) { new It(&k); new I2(1, 2); (void)(I2)k; (void)static_cast<I2>(k); (void)static_cast<Mt>(k); }
I2 h(int k) { return I2(k); }
template <class T> T t(int k) { return T(k); } int u = t<int>(3); Mt w = t<Mt>(4);
