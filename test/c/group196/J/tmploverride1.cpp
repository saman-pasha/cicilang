// a class template's override and final faults: its own where no base depends on a parameter, an instance's where one asks it (1.6.214)
struct B { virtual void f(); void g(); virtual void c() const; };
template <class T> struct E1 : B { void h() override; };
template <class T> struct E2 : B { void f() override; void g() override; };
template <class T> struct E3 { void h() override; void i() final; };
template <class T> struct E4 : B { void f(T) override; };
template <class T> struct E5 : B { void c() override; };
template <class T> struct E6 : B { ~E6() override; };
template <class T> struct F1 : T { void h() override; };
template <class T> struct F2 { virtual void h(); };
template <class T> struct F3 : F2<T> { void i() override; };
template <class T> struct F4 : F2<int> { void i() override; };
int k = zz;
E1<int> e1;
E1<long> e2;
F1<B> f1;
F3<int> f3;
int k2 = zz;
