struct A { int m() &; int m() &&; template <class T> int k(T) const &; }; int (A::*p)() & = &A::m; int (A::*q)() = &A::m; int (A::*r)(int) const & = &A::k;
int main() { return 0; }
