struct S { int a; S(int x) : a(x) {} };
template <class T> struct Q { static const int n = 3; static T by[2]; };
template <class T> T Q<T>::by[2] = {n, 1};
int main() { return Q<S>::by[0].a - 3; }
