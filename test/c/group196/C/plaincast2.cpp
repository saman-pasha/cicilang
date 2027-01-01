// 1.6.214: a function hides the class of its name, qualified too ([basic.scope.hiding]/2)
struct S { int a, b; }; int S(int x) { return x + 1; } namespace n { struct Q { int a; }; int Q(int x) { return x * 2; } }
int main() { struct S s = { 1, 2 }; struct n::Q q = { 3 }; return ::S(4) + S(5) + n::Q(6) + s.b + q.a - 28; }
