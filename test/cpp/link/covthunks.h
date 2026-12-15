// covariant overrides whose result needs an adjustment, by their covariant thunks' Itanium names (1.6.152): `_ZTc', the this
// adjustment and the result's, through a second base and through a virtual base
struct A { int a = 1; virtual int fa() const; virtual ~A(); };
struct B { int b = 2; virtual B *clone() const; virtual int id() const; virtual ~B(); };
struct D : A, B { int d = 3; D *clone() const override; int id() const override; };
struct V { int v = 4; virtual V *mk() const; virtual int vid() const; virtual ~V(); };
struct W : virtual V { int w = 5; W *mk() const override; int vid() const override; };
struct E : A, B { int e = 6; E *clone() const override; int id() const override; };
B *helper_make_d();
int helper_use_w(const V *v);
int helper_use_e(const B *b);
