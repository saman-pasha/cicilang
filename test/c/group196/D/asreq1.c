// a static assertion's requirement as the program writes it: a sizeof's operand and the parentheses
int c[3]; struct s { int a; char b[4]; } v, *p;
_Static_assert(sizeof c == 32, "c");
_Static_assert(sizeof(c) == 32, "c");
_Static_assert(sizeof (c) == 32, "c");
_Static_assert(sizeof c[0] == 32, "c");
_Static_assert(sizeof v.a == 1, "c");
_Static_assert(sizeof(int) == 1, "c");
_Static_assert(_Alignof(int) == 1, "c");
_Static_assert(sizeof(struct s) == 1, "c");
_Static_assert(sizeof(int[3]) == 1, "c");
_Static_assert(sizeof "ab" == 1, "c");
_Static_assert(sizeof sizeof c == 1, "c");
_Static_assert(sizeof(c) / sizeof(c[0]) == 4, "c");
_Static_assert(sizeof((c)) == 4, "c");
_Static_assert(sizeof c > 1 && sizeof (v) == 3, "c");
_Static_assert((sizeof c) == 3, "x");
_Static_assert(sizeof (c)[0] == 3, "x");
_Static_assert(sizeof p->b == 3, "x");
_Static_assert(sizeof *p == 3, "x");
_Static_assert(sizeof(*p) == 3, "x");
_Static_assert(sizeof(struct s) + sizeof c == 3, "x");
_Static_assert(sizeof -1 == 3, "x");
_Static_assert(!sizeof c, "x");
int main(void) { int loc[2]; _Static_assert(sizeof loc == 3, "x"); struct t { char a; _Static_assert(sizeof(int) == 3, "y"); }; return sizeof loc; }
