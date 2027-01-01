node { char *name; }
static node g;
static void keep(char *s) { g.name = s; }
int main(void) { char buf[4] = "a"; keep(buf); return 0; }
