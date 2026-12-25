// 1.6.214: a default member initializer is held to the type that its class's own typedef gives, not the file's of the name
struct In { int a; }; typedef In V; typedef int T; typedef double D;
struct Out { double a; };
struct A { typedef Out V; using T = double; typedef T D; V v = { 0.5 }; T t{1.5}; D d{2.5}; T ts[2] = {1.5, 2.5}; const V w = {0.25}; T *p = nullptr; };
struct B { typedef char T; typedef In D; D d = { 1 }; T t{65}; };
int main() { A a; B b; return (int)(a.v.a * 2 + a.t * 2 + a.d * 2 + a.ts[1] * 2 + a.w.a * 4) + b.d.a + b.t - 65 - 16; }
