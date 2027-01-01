enum E : char { A = 1, B = 2 };
int loc() { enum E { A = 11 }; typedef E T; T q = A; return q; }
template <class T> T tp(T x) { enum E : T { A = 3 }; E e = A; return x * e + sizeof(E); }
int self() { enum { B = B + 5 }; return B; }
extern "C" int printf(const char *, ...); int main() { printf("%d %d %d\n", loc(), tp<char>(2), self()); }
