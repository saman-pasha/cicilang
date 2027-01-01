// A CALL OF A DELETED OVERLOAD, THE NOTES OF EACH CANDIDATE (1.6.219)
struct S { void f() = delete; void f(int) = delete; void f(char *); static int g(double) = delete; static int g(int); };
void h(int) = delete;
void h(char *);
int main() { S s; s.f(); s.f(1); S::g(2.5); h(3); return S::g(1); }
