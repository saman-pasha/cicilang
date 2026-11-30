int f() { return gv + 1; }
int gv = 4;
int main() { return f() - 5; }
