// one item too many in an anonymous struct's braces, and after them (1.6.196)
struct S { int a; struct { int b, c; }; int d; };
S s = { 1, { 2, 3, 4 }, 5 };
S t = { 1, { 2, 3 }, 4, 5 };
int main() { return 0; }
