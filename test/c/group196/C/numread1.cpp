struct Err { int pos; const char *what; }; struct Tok { int k; int at; }; struct P { Tok t; int a; int *q; int r1() { throw Err{ t.at, "e" }; } int r2() { throw Err{ a, "e" }; } int r3(int x) { throw Err{ x, "e" }; } int r4() { throw Err{ a + 1, "e" }; } int r5() { throw Err{ this->a, "e" }; } };
void f(Tok *p) { throw Err{ p->at, "e" }; } void g(Tok &p) { throw Err{ p.at, "e" }; }
int main() {}
