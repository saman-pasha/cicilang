// an instance whose member names a specialization's type (1.6.214)
template<class T> struct Traits { typedef T type; };
template<> struct Traits<void> { typedef int type; };
template<class T> struct Hv { typename Traits<T>::type a; T *p; T f(); };
Hv<void> hv;
int main() { return hv.a; }
