struct S { int a; }; S mk(); struct C { S &&f() { return mk(); } }; int main() { return 0; }
