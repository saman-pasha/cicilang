template<class T> struct A1 { T a; };
template<class T> struct A5 { A1<T> m; };
A1<void> v1;
A5<void> v5;
