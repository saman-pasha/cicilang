// AN ASSIGNMENT IN PARENTHESES AFTER A NAME, AN OBJECT AND A PARAMETER (1.6.219)
int a = 2;
int b(a = 1);
struct S { int v; S(int); };
S s(a = 3);
int main() { int x(a = 4); auto l = [](int, nosuch = 2) { return 1; }; return x + b; }
