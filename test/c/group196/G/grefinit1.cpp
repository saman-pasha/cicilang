// a global and a static local of a plain struct with a reference or a const member, initialized at run time: no assignment of the program's (1.6.196)
struct R { int a; int &b; int c; }; struct K { const int a; int b; }; int k = 5; int f() { return 7; } K gk = { f(), 2 }; int main() { static R gr = { 1, k, 3 }; static K sk = { f(), 3 }; return gr.b + gr.c + gk.a + sk.a; }
