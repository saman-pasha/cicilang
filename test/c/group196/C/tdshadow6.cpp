// 1.6.214: ... and the word once, at the member
struct In { int a; }; struct Out { double a; }; typedef Out V;
struct A {
  typedef In V;
  V v = { 0.5 };
};
int main() { A a; return a.v.a; }
