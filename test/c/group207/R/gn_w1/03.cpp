namespace n { struct Q { }; typedef Q QT; using QP = Q *;
int f(QT, int) { return 2; }
int f(QP) { return 3; }
int g(QP p) { return 1; }
int h(QT q, const QT &r) { return 1; } }
int main() {
  n::f(1, 2);
  n::f(3.5);
  n::QT t = 1;
  n::QP p = 2;
  n::g(1);
  n::h(n::Q(), 1);
  n::QP q; q = 1;
  int k = t;
  int *i = p; i = q;
  return t; }
n::QP r1() { return 1; }
n::QT r2() { return 1; }
