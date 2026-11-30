struct S { int m = later(); };
int later() { return 1; }
int main() { S s; return s.m - 1; }
