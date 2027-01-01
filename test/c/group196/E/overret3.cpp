struct V { virtual V *clone() const = 0; virtual ~V() {} };
template <class D> struct Node : V { D *clone() const override { return new D(static_cast<const D &>(*this)); } };
struct Num : Node<Num> { int v; };
int main() { Num n; return 0; }
