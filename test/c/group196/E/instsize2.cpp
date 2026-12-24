struct P { int f(); };
template <class T> struct D : T { int f() override { return 1; } };
int main() { return sizeof(D<P>); }
