struct NoD { ~NoD() = delete; int k; }; struct Ok { ~Ok(); int k; }; struct NoB { protected: ~NoB() {} };
struct A {
  NoD p;
  ~A() {}
};
struct B { Ok o; ~B() {} }; struct C : NoB { ~C() { } };
struct D { NoD q[2];
  ~D(); };
D::~D() { }
int main() { return 0; }
