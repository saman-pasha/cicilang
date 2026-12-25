// a class template's instance's faults and assertions stand where it is asked (1.6.214)
struct B { virtual void f(); void g(); virtual void c() const; };
template <class T> struct F1 : T { void h() override; };
template <class T> struct F2 { virtual void h(); };
template <class T> struct F3 : F2<T> { void i() override; };
F1<B> f1;
F3<int> f3;
int k2 = zz;
template <class T> struct A5 { static_assert(sizeof(T) == 1, "no"); };
A5<int> e5;
int k5 = z0;
void h5() { int a = z1;
 A5<long> e5;
 int b = z2; }
void g5() { A5<short> e5; }
int k6 = z3;
