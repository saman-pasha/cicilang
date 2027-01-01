template <class T> struct A { int x; };
template <class T> struct B : A<T> { using A<T>::y; using A<T>::x; };
struct D : A<int> { using A<int>::y; using A::x; };
int main() { B<int> b; }
