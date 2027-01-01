namespace n { struct Base { virtual void f(int); virtual void g() const; virtual int k(int, int); virtual void m(int); virtual void m(char); void p(int); int a; }; }
struct Der : n::Base { void f(double); void g(); int k(int); void m(int); void p(char); };
struct D3 : Der { void f(long); virtual void g(int); };
struct R1 { virtual int f(int) const; virtual long h(int); }; struct R2 { virtual void f(char); };
struct RR : R1, R2 { using R1::h; int f(int, int); int h(char); static int q(int); };
struct Q1 { virtual void f(int) volatile; virtual void z(int); virtual void z(long); }; struct Q2 : Q1 { void f(int) const; void z(char); };
template <class T> struct TB { virtual void f(T); }; struct TD : TB<int> { void f(char); }; template <class T> struct TE : TB<T> { void f(char); };
struct U1 { virtual void a(int); virtual void a(); }; struct U2 : U1 { using U1::a; void a(char); }; struct U3 : U1 { void a(int) override; };
