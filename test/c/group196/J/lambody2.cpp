// references to what a closure captured, bound in its body (1.6.214)
struct S { int a; int *b; };
int f1(int p, int *q) {
  auto l2 = [=]() mutable { int &&r = p; return 1; };
  auto l3 = [=]() mutable { S &r = q; double &d = p; return 1; };
  auto l4 = [=]() { int &r = p; return 1; };
  auto l5 = [&]() { int &r = p; return r; };
  auto l6 = [&]() { double &r = p; int &&z = p; return 1; };
  auto l7 = [=]() mutable { int &r = p; const int &c = p; const double &d = p; int *&m = q; return r + c; };
  auto l8 = [p]() { const int &r = p; return r; };
  auto l9 = [x = p, &y = p]() { int &r = y; int &s = x; return r + s; };
  return 0;
}
