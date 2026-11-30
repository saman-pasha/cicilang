struct S { enum E { foo = 3 }; int f() { return foo(1); } };
int main() { S s; return s.f(); }
