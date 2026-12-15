// refused: a volatile object's call of a member that is not volatile (1.6.152; it was 'no member named')
struct A { int f() { return 1; } };
int main() { volatile A a; return a.f(); }
