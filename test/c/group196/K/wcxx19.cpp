int g; int fr();
struct A { int m; static int s; int k() const; static int sk();
  int f(int p) { auto l1 = [this] { return 1; }; auto l2 = [this] { return m; }; auto l3 = [this] { return k(); }; auto l4 = [this] { return s; }; auto l5 = [this] { return g; }; auto l6 = [this](int z) { int q = z; return q; }; auto l7 = [this] { return this->m; }; auto l8 = [this] { return fr(); }; auto l9 = [this] { return sk(); };
    auto l10 = [*this] { return 1; }; auto l11 = [this, p] { return p; }; auto l12 = [=] { return 1; }; auto l13 = [this, p] { return m; };
    return l1() + l2() + l3() + l4() + l5() + l6(1) + l7() + l8() + l9() + l10() + l11() + l12() + l13(); }
  int h(); };
int A::h() { auto l = [this] { return 2; }; auto l2 = [this] { return m; }; return l() + l2(); }
struct B : A { int j() { auto l = [this] { return m; }; auto l2 = [this] { auto i = [this] { return k(); }; return i(); }; auto l3 = [this] { auto i = [this] { return 2; }; return i(); }; return l() + l2() + l3(); } };
