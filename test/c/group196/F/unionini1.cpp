union G { char ch; short s; }; struct P { int a, b; };
struct A { union { char ch; short sh[3]; } un; struct { int x, y; } st; G g; P p; A(char k) : un{k}, st{k, 2}, g{k}, p{k, 4} {} };
struct B { union { char ch; long l; } un; int z; constexpr B(char k) : un{k}, z(k) {} }; constexpr B gb(5);
int main() { A a(3); B b(4); return a.un.ch + a.st.x + a.st.y + a.g.ch + a.p.a + a.p.b + b.un.ch + gb.un.ch + gb.z; }
