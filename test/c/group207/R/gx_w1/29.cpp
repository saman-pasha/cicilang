struct S { enum E { a, b }; int k; typedef int T; static int f(); };
using S::a;
using S::k;
using S::T;
using S::f;
int main() { }
