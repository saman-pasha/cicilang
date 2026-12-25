struct D { int who() { return 1; } int v; static int s; }; struct B { int k; }; struct D2 : D {};
int f1(B *q) { return q->D::who(); }
int f2(B &q) { return q.D::who(); }
int f3(B &q) { return q.D::v; }
int f4(B *q) { return q->D::v; }
int f5(B *q) { return (*q).D::who(); }
int f6(B *q) { return (*q).D::v + q->D::s; }
int f7(B *q) { return q->D::nope(); }
int f8(B *q) { return q->zz::nope(); }
int f9(D *q) { return q->D::nope(); }
struct E1 : B { int g() { return this->D::who(); } int h() { return B::k; } };
int f10(D2 q) { return q.D::who() + q.D::v; }
