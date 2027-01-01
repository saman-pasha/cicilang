namespace n { struct B { struct C *c; }; int g(B &b) { return b.c->x; } int h() { return sizeof(struct C); } struct C { int x; }; }
