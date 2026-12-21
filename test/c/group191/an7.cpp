struct S { struct { int a; }; };
int main() { S s; s.a = 1; return s.a - 1; }
