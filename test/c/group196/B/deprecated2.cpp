// a deprecated overload beside another, over several lines (1.6.196)
[[deprecated("why")]] int f(int);
int f(int x) { return x; }
int f(double x) { return (int)x; }
struct S { [[deprecated]] int s() { return 1; } int s(int) { return 2; } };
int main() { S o; return f(1) + f(2.5) + o.s(2) + o.s() + o.s(3) +
  f(1) +
  o.s(); }
