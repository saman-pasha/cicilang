extern "C" int printf(const char *, ...);
namespace app { template <class T> struct Conv { int n; Conv() : n(1) {} ~Conv() { printf("~g "); } };
template <> struct Conv<int> { int n; Conv(int p); Conv(); ~Conv(); };
template <class T> struct G { int n; G(); G(int); ~G(); };
}
app::Conv<int>::Conv(int p) : n(p) {}
app::Conv<int>::Conv() : n(5) {}
app::Conv<int>::~Conv() { printf("~i "); }
template <> app::Conv<long>::Conv() : n(9) {}
template <> app::Conv<long>::~Conv() { printf("~l "); }
template <class T> app::G<T>::G() : n(3) {}
template <class T> app::G<T>::G(int k) : n(k) {}
template <class T> app::G<T>::~G() { printf("~G "); }
int main() { app::Conv<int> a(2), b; app::Conv<char> c; app::Conv<long> d; app::G<int> e, f(8); printf("%d %d %d %d %d %d\n", a.n, b.n, c.n, d.n, e.n, f.n); }
struct Out { template <class T> struct In { int n; In(); ~In(); int g(); }; };
template <class T> Out::In<T>::In() : n(6) {}
template <class T> Out::In<T>::~In() { printf("~In "); }
template <class T> int Out::In<T>::g() { return n; }
template <class T> struct Tt { struct In { int n; In(); ~In(); }; };
template <class T> Tt<T>::In::In() : n(7) {}
template <class T> Tt<T>::In::~In() { printf("~T "); }
struct Run { Run() { Out::In<int> a; Tt<int>::In b; printf("%d %d %d\n", a.n, a.g(), b.n); } } run;
