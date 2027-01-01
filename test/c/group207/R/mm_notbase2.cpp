struct D { int who() { return 1; } int v; static int s; }; struct B { int k; }; struct D2 : D {};
namespace n { struct Q { int who(); }; template <class T> struct TT { int k; }; }
int f1(n::TT<int> *q) { return q->D::who(); }
int f2(n::Q *q) { return q->D::who(); }
int f3(B *q) { return q->n::Q::who(); }
int f4(const B *q) { return q->n::TT<int>::k; }
template <class T> int f5(T *q) { return q->D::who(); }
int f6(D2 *q) { return f5(q); }
int f7(B *q) { return q->D::operator=(*q).k; }
