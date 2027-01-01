struct A { int m() &; int m() &&; int n(int); int n(long); int o() const; int o(); };
int (A::*q)() = &A::m;
int (A::*r)(char) = &A::n;
int (A::*s)() volatile = &A::o;
int (A::*t)() const = &A::o;
int main() { int (A::*u)(char) = &A::n; return 0; }
