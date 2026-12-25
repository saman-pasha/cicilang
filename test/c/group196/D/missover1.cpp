struct A { virtual int f(int) { return 1; } virtual int g(int) const { return 3; }
  virtual int h() { return 2; } virtual int operator+(int) { return 1; } virtual ~A() {} };
struct B : A { int f(int) override { return 5; }
  int g(int) const { return 6; }
  int h(); int operator+(int) { return 2; } int g(int) { return 7; } };
int B::h() { return 3; }
struct C : A { int f(int) { return 5; } int g(int) const { return 6; } };
struct D : B { ~D() {} int f(int) final { return 1; } int h() { return 2; } };
struct E : A { int f(int) override; ~E(); virtual int g(int) const; static int s(); }; E::~E() {} int E::f(int) { return 1; } int E::g(int) const { return 2; }
struct M { virtual void p() = 0; }; struct F : B, M { void p() override {}
  int h() { return 4; } }; namespace n { class G : public F { public: void p(); int h() override { return 1; } }; void G::p() {} }
struct Vb { virtual void nv() {} virtual int nw(int) { return 0; } }; struct N1 { virtual void a() {} void nv() {}
  int nw(int) { return 1; } }; struct N2 : N1 { void a() override {} void nv() {}
  int nw(int) { return 2; } };
int main() { struct L : A { int f(int) override { return 1; }
    int h() { return 2; } }; L l; D d; n::G g; return d.f(1) - 1 + l.h() + g.h() - 3; }
