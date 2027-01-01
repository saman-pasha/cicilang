extern "C" int printf(const char *, ...);
template <class T1> struct S1 { typedef T1 vt1; operator vt1(); operator T1 *(); int f1(); };
template <class T1> S1<T1>::operator typename S1<T1>::vt1() { return 1; }
template <class T1> S1<T1>::operator typename S1<T1>::vt1() { return 1; }
template <class T1> S1<T1>::operator T1 *() { return 0; }
template <class T1> S1<T1>::operator T1 *() { return 0; }
template <class T1> int S1<T1>::f1() { return 0; }
template <class T1> int S1<T1>::f1() { return 0; }
int go1() { }
struct S2 { typedef int vt2; operator vt2(); operator int *(); struct N2 { }; operator N2(); };
S2::operator S2::vt2() { return 1; }
S2::operator S2::vt2() { return 1; }
S2::operator int *() { return 0; }
S2::operator int *() { return 0; }
S2::operator S2::N2() { return {}; }
S2::operator S2::N2() { return {}; }
int go2() { }
int main() { return 0; }
