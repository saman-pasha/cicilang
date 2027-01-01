// THE BRACES' AND THE CONVERSION'S WORD AFTER A NARROWING'S ERROR (1.6.219)
int g() {
  return {2.5};
}
int g1() {
  return {300};
}
unsigned char g2() {
  return {300};
}
int g3() {
  return {2.0};
}
struct S { int m{2.5}; };
struct S1 { int m = {2.5}; };
struct S2 { int m{2.5}; S2() {} };
struct S3 { unsigned char c{300}; };
void h(int);
struct S4 { int a; int b; };
int main() {
  S s; S s1; S1 q; S2 r; S3 t;
  int a = {2.5};
  int b{2.5};
  h({2.5});
  a = {2.5};
  int c[2] = { {2.5}, 1 };
  S4 u = { 2.5, {1} };
  S4 v = { {2.5}, 1 };
  int *p = new int{2.5};
  int w = int{2.5};
  return s.m;
}
