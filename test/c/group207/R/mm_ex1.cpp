struct S { int a = 0; int b[2]; };
struct M { int b[2]; int c[2] = {1, 2, 3}; M() : b{1, 2, 3} {} };
struct K { int a; char s[2]; int m[2][2]; K(int x) : a(x), s{"abc"}, m{{1, 2, 3}, {4}} {} };
struct Q { int b[2]; };
S g = {1, {2, 3, 4}};
Q q = {{2, 3, 4}};
int main() { S s = {1, {2, 3, 4}}; Q r{{1, 2, 3}}; static S t = {1, {2, 3, 4}};
 S *p = new S{1, {5, 6, 7}}; delete p; int z[2] = {1, 2, 3}; return 0; }
