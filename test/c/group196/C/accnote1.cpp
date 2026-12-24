extern "C" int printf(const char *, ...);
class D1 { ~D1(); }; class D2 { public: D2(); private: int k; ~D2(); friend class Z; };
struct S { int a; private: int b, c = 3; int arr[3]; typedef int T; enum E { e1, e2 }; struct In { int q; }; void m() const; int operator+(int); static void st(); template <class U> void tm(U); operator int(); int operator[](int); protected: int p1; void over(int); public: void over(long); };
class B1 { protected: int bp; int bv; }; class B2 : B1 { int ow; public: using B1::bv; }; class B3 : public B1 { }; template <class T> class Bx { T t; void f(); };
int main() {
  D1 d1;
  D2 d2;
  S s;
  s.b = 1;
  s.c++;
  s.arr[0] = 2;
  S::T tt;
  int x = S::e2;
  S::In in;
  s.m();
  s + 1;
  S::st();
  s.p1 = 2;
  s[2];
  B2 b2;
  b2.bp = 1;
  b2.ow = 2;
  B3 b3; b3.bp = 1;
  Bx<int> bx;
  bx.t = 1;
  bx.f();
}
