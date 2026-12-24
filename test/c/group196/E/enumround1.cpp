enum E : char { A = 1, B = 2 };
int loc() { enum E { A = 11 }; typedef E T; return 0; }
template <class T> T tp(T x) { enum E : T { A = 3 }; return x; }
int self() { enum { B = B + 5 }; return B; }
int main() { return 0; }
