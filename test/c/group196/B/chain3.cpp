int f(int a, int b, int c) { return a < b < c; }
int g(int a, int b, int c) { return (a < b) < c; }
struct S { int m(int a, int b, int c) { return a > b > c; } };
int main() { return 0; }
