template <class T> struct P { virtual int f(); };
template <class T> struct Q : P<T> { int f() override; int g() override; };
template <class T> struct K { int n; T q; };
template <class T> struct K2 { int n; T q; };
template <class T> struct KP { int n; T *q; };
KP<K2<K<Q<char>>>> k0;
K2<K<Q<int>>> k3;
int main() { return k0.n; }
