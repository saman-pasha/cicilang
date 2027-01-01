// a member defined out of its class template names the types that the class declares (1.6.218)
struct B { typedef int bt; };
template <class T> struct Q : B { typedef T vt; int o(int j); struct In { typedef T it; int m(int k); }; template <class U> int g(U u); Q(); };
template <class T> int Q<T>::o(int j) { vt v; bt w; In x; return j; }
template <class T> int Q<T>::In::m(int k) { it v; vt w; return k; }
template <class T> template <class U> int Q<T>::g(U u) { vt v; return 0; }
template <class T> Q<T>::Q() { vt v; }
template <class T> struct R : Q<T> { int h(); using typename Q<T>::vt; };
template <class T> int R<T>::h() { vt v; typename Q<T>::In y; return 0; }
namespace n { template <class T> struct N { using a = T; a k(); }; }
template <class T> typename n::N<T>::a n::N<T>::k() { a z = 1; return z; }
template <> struct Q<char> { typedef char ct; int o(int j); };
int Q<char>::o(int j) { ct c = 1; return c; }
template <class T> struct Q<T *> { typedef T pt; int o(int j); };
template <class T> int Q<T *>::o(int j) { pt c = 1; return c; }
template <class T> struct U2 { typedef T ut; };
template <class T> struct Z { struct Jn : U2<int> { int m(); }; template <class U> struct Kn { typedef U ku; T m(); }; };
template <class T> int Z<T>::Jn::m() { ut x = 1; return x; }
template <class T> template <class U> T Z<T>::Kn<U>::m() { ku x = 1; return x; }
template <class T> struct Y : U2<int> { int m(); };
template <class T> int Y<T>::m() { ut x = 1; return x; }
int main() { Q<int> q; return q.o(0); }
