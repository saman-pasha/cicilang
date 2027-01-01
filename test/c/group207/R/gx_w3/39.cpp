struct C; struct B { C *c; B *n; C *a[2]; C &r; };
int h(B &b) { return
 b.c->x; }
struct C { int x; };
int main() { }
