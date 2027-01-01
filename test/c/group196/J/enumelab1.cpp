struct S { int a; } s;
enum D { D1 } d;
enum class F { F1 } f1;
struct S s2; enum D d2; S s3; D d3;
void f() {
  struct L { int a; } l;
  enum M { M1 } m;
  int *p;
  p = s;
  p = d;
  p = f1;
  p = s2;
  p = d2;
  p = s3;
  p = d3;
  p = l;
  p = m;
  auto z = d; p = z;
  auto w = s; p = w;
  p = &d;
  p = &s;
  p = &m;
}
