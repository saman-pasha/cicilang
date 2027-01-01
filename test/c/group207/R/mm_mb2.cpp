template <class T> struct TA { enum Ver { X, Y }; struct In { T k; }; typedef T I; };
struct B : TA<int> { void go(Ver); Ver ret(In, I); static int cnt(const In *); };
void B::go(Ver v) { (void)v; }
B::Ver B::ret(In i, I j) { return i.k > j ? X : Y; }
int B::cnt(const In *p) { return p->k; }
struct D : B { void go2(Ver v, In); };
void D::go2(Ver v, In i) { go(v); }
int main() { D b; b.go(B::X); B::In i{3}; b.go2(B::Y, i); return b.ret(i, 2) == B::X ? B::cnt(&i) - 3 : 1; }
