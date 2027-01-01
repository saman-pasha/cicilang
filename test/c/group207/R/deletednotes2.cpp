// CALLS THAT CHOOSE ONE OF TWO DELETED OVERLOADS THAT FIT (1.6.219)
void f(int) = delete; void f(long) = delete; void f(char *);
struct S { void g(int) = delete; void g(double) = delete; void g(S); };
int main() { S s; f(1); s.g(1); s.g('a'); return 0; }
