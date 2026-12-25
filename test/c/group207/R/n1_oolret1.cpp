template <class T> struct S { typedef T vt; vt g(); T h(); int i(int); static T j(); template <class U> U k(U); const T *l(); vt &m(); void n(); };
template <class T> int S<T>::g() { return 0; }
template <class T> typename S<T>::vt S<T>::h() { return 0; }
template <class T> long S<T>::i(int) { return 0; }
template <class T> int S<T>::j() { return 0; }
template <class T> T *S<T>::l() { return 0; }
template <class T> T &S<T>::m() { return 0; }
template <class T> int S<T>::n() { return 0; }
int main() { S<long> s; return 0; }
