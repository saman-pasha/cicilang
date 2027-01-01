// an object, a temporary, a copy, a new and a delete whose constructor or destructor is private or protected there
class C { C(); int a; public: C(int); static C make() { return C(); } static C *mk() { C x; return new C; } friend int fr(); friend class Fr; };
class D { ~D(); public: D(); static void d() { D x; } };
struct P { P(int); private: P(const P &); P(double); protected: P(char); };
struct Q : P { Q() : P('a') {} };
class Si { Si() {} public: static Si &get() { static Si s; return s; } };
struct Cd { private: Cd() = default; }; struct Ce { protected: ~Ce(); };
int fr() { C c; return 0; } class Fr { C m; Fr() {} };
int f(P &p, C k) {
  C l1; D l2; C l4(1); C l5 = 2;
  C *p1 = new C;
  C *p2 = new C();
  C();
  P q = p;
  P q1(1.5);
  P q2('a');
  P q3(1);
  Si &s = Si::get(); Si t;
  Cd cd; Ce ce; D *dp = new D; delete dp;
  auto lam = [] { C x; return 1; };
  return 0;
}
C c1;
D d1;
C arr[2];
static C c3 = C();
