#include <string>
class Q; class R; template <class T> struct H { T t; }; struct W;
struct B { Q *q; R &r; std::string s; H<int> h; static Q sq; struct In; In *i; Q f(); };
class Q { public: int a; }; struct C { Q q; B *b; }; class R { }; struct D : Q { R r; Q q2[2]; };
template <class T> struct V { W *w; T t; struct Z { int k; } z; Z z2; };
struct W { V<int> v; }; typedef struct Y Y; struct Y { int k; }; struct X { Y y; };
namespace n { class K; class K { }; struct M { K k; }; }
int main() { D d; X x; x.y.k = 1; W w; w.v.t = 2; C c; c.q.a = 1; n::M m; (void)m; (void)d; return x.y.k + w.v.t + c.q.a - 4; }
