// ... and that a designated list gives none (1.6.196)
struct R { int a; int &r; int c; };
R q{ .a = 1 };
int z;
R q1{ .a = 1, .r = z };
int f() { R x{ .a = 1, .c = 3 }; return x.a; }
int g() { R x{ .r = z, .c = 3 }; return x.a; }
int main() { return 0; }
