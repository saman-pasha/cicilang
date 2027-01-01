// A CONST OBJECT BY AN ALIAS'S NAME (1.6.83): its non-const member, in clang++'s words with the alias and its aka
struct S { int v; int get() { return v; } };
using CS = const S;
int main() { CS s{}; return s.get(); }
