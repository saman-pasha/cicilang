int f(int (^b)(int)); int (^g)(int); typedef int (^BT)(int); BT h; int k = sizeof(BT); struct S { BT b; int (^c)(void); };
int m(struct S *s) { BT x = 0; x = s->b; return x != 0 && s->c == 0; }
