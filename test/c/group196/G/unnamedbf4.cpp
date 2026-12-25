// ... a literal for a class's enumeration after an unnamed bit-field, and one for the int after it (1.6.196)
struct S { enum T { U, V }; char a; int : 8; T t; int n; };
struct Q { enum T { U, V }; char a; int : 8; T t; int n; int f() const { return n; } };
S s = { 'a', S::V, 2 };
Q q = { 'a', Q::V, 2 };
int main() { S a = { 'a', S::V, 2 }; Q b = { 'a', Q::V, 2 }; S c = { 'a', 1, 2 }; Q d = { 'a', 1, 2 }; return a.n + b.n + c.n + d.n; }
