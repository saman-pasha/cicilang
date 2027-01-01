// an incomplete type's tentative definition is an error at the unit's end (1.6.196; C17 6.9.2/3)
struct S;
struct S s;
int f(void) { return a1; }
struct T t;
int g(void) { return a2; }
int main(void) { return 0; }
