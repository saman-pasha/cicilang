// a store into -> over a record (1.6.196)
struct P { int x, y; };
int a(struct P q) { q->x += 1; q->x++; ++q->y; q->x = zz; return -q->x; }
int main(void) { return 0; }
