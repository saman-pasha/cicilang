/* a refusal after #line: its here(F, L) names orig.c, line 41 (1.6.162) */
typedef struct v { int a; } v;
#line 40 "orig.c"
static int get(const v *own) {
    return own->a;
}
