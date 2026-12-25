// a reference member that no item gives, in an object of file scope and in an anonymous struct's braces (1.6.196)
struct R { int a; int &r; int c; };
R q{ 1 };
R q3 = { 1 };
struct Q { int a; struct { int b; int &r; }; int d; };
int z; Q s = { 1, { 2, z }, 5 };
Q t = { 1, { 2 }, 5 };
int f() { Q u = { 1, { 2 }, 5 }; return u.a; }
int main() { return 0; }
