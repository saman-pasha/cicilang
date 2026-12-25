// A LAMBDA THAT CAPTURED `THIS' BESIDE AN ANONYMOUS UNION (1.6.219)
struct S { int m;
  int f() { union { int i; char c[4]; }; i = 1; auto l = [this] { return i + m; }; return l(); }
  int g() { union { int i; char c[4]; }; i = 1; auto l = [this, &x = m] { return c[0] + x; }; return l(); }
};
int main() { S s = { 1 }; return s.f() + s.g(); }
