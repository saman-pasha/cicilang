struct O { struct In { }; enum E { a }; int f(In, int); int f(E); int g() { return f(1.5, 2); } }; int main() { O o; O::In i; o.f(i); o.f(2, 2); O::E e = i; }
