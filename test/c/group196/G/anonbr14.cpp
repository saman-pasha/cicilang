// one item too many in an anonymous struct's own braces: a global's list, a local's, a direct one's and an assignment's (1.6.196)
struct S { int a; struct { int b, c; }; int d; };
S s = { 1, { 2, 3, 4 }, 5 };
int f() { S x = { 1, { 2, 3, 4 }, 5 }; return x.a; }
int g() { S x{ 1, { 2, 3, 4 }, 5 }; return x.a; }
int h() { S x; x = { 1, { 2, 3, 4 }, 5 }; return x.a; }
S t = { 1, { 2, 3 }, 4, 5 };
int main() { return 0; }
