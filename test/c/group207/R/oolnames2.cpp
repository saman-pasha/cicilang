// ... and one that nothing declares has its word (1.6.218)
template <class T> struct Q { typedef T vt; int o(int j); struct In { int m(int k); }; };
template <class T> int Q<T>::o(int j) { nosuch v; return j; }
template <class T> int Q<T>::In::m(int k) { nosuch2 v; return k; }
template <class T> struct P { int x; };
template <class T> void f(T t) { nosuch3 w; }
int main() { return 0; }
