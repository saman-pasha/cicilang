struct Root { int k; Root(int x) : k(x) {} }; template <class T> struct Rt { T k; Rt(T x) : k(x) {} };
template <class T> struct A : Rt<T> { using Base = Rt<T>; using Base::Base; }; template <class T> struct B : Rt<T> { using Rt<T>::Rt; }; template <class T> struct C : Rt<T> { typedef Rt<T> Up; using Up::Up; }; struct D : Root { using R = Root; using R::R; };
int main() { A<int> a(1); B<int> b(2); C<int> c(3); D d(4); return a.k + b.k + c.k + d.k - 10; }
