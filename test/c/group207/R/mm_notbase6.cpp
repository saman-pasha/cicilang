struct D { int who() { return 1; } int v; }; struct B { int k; };
template <class T> int f5(T *q) { return q->D::who(); }
int main() { D d; B b; b.D::~D(); return f5(&d); }
