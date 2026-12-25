// A VIRTUAL MEMBER FUNCTION'S POINTER AS A TEMPLATE'S ARGUMENT, whose value is the slot's.
struct S { int m; int g() { return m; } virtual int v() { return 5; } };
template<int (S::*F)()> int cf(S &s) { return (s.*F)(); }
int main() { S s; s.m = 7; return cf<&S::v>(s); }
