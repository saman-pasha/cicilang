// ... and no other's; an instance's name in the notes is the program's, `p2::mt', where two namespaces have it.
namespace p1 { template <class T> int mt(T x, int y) { return x + y; } class G { int g; }; int pn(int); }
namespace p2 {
class G { int g; public: G() {} friend int pn(G &); };
int pm(G &a) { return a.g; }
template <class T> int mt(T x) { return x.g; }
}
int p3(p2::G &a) { return a.g; }
int main() { p2::G a; return p2::mt(a); }
