namespace n { struct A { enum Ver { X, Y }; struct In { int k; }; }; struct B : A { void go(Ver); Ver ret(In); B(Ver v, int); int k; }; }
void n::B::go(Ver v) { (void)v; }
n::B::Ver n::B::ret(In i) { return i.k > 2 ? X : Y; }
n::B::B(Ver v, int z) : k(z + v) {}
int main() { n::B b(n::A::Y, 3); b.go(n::A::X); n::B::In i{3}; return b.ret(i) == n::A::X ? b.k - 4 : 1; }
