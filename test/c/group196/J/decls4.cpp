// specifiers that only a class's member may have, a static member's initializer, an override's qualifiers, parameters where none may stand
mutable int m1;
virtual int m2;
friend int m3;
int f() { friend int x; return 0; }
int g() { virtual int y; return 0; }
int h() { mutable int w; int &r; return 0; }
struct I { static int s = 1; static const int k = 2; static inline int j = 3; inline static int l{4}; static constexpr int n = 5; };
struct J { operator int(int); };
struct K { ~K(int); };
struct A { virtual void f(); virtual void g() const; virtual int h(int); };
struct C : A {
  void f() const override;
  void g() override;
  int h(int) override;
};
struct E : A { };
struct G : E { void f() const override; void g() const override; };
