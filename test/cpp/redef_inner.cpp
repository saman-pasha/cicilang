int main() { int x = 1; { int x = 2; } int y = 1; int y = 2; return x + y; }
