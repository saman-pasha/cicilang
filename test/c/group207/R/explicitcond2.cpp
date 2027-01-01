// ... and where the condition holds, clang++'s words.
template <class A, class B> struct cv { static const bool v = false; };
template <class T> struct W { T v; template <class U> explicit(!cv<U, T>::v) W(U u) : v(u) {} };
int main() { W<long> w = 5; return 0; }
