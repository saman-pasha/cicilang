/* the notes of a format's word in a macro's argument, by the word (1.6.170): the NUL's word and an argument that the format does
   not use by the format's pieces and its argument; a specifier's word each level; a string plus an integer; an argument that a
   macro's call writes; the order of the notes, an argument's own macros first */
int printf(const char *, ...);
int f2(int);
#define P(f, ...) printf(f, __VA_ARGS__)
#define Q(...) printf(__VA_ARGS__)
#define S(b, ...) __builtin___sprintf_chk(b, 0, __builtin_object_size(b, 1), __VA_ARGS__)
#define ID(x) x
#define APPLY(f, x) f(x)
#define OBJ i
#define FMT "%s\n"
#define FY "%y\n"
#define PRI "ld"
#define Q2(x) printf("%s\n", ID(x))
#define W(x) ID(x)
struct T { int m; };
void f1(char *b, int i) {
  P("a\0b %d\n", i);
  Q("a\0b %d\n", i);
  P("%d\n", i, i);
  Q("%d\n", i, i);
  S(b, "ab\0c");
  S(b, "%d", i, i);
  S(b, "abc" + 1);
  Q("abc" + 1);
  P("abc" + 1, i);
  printf(ID("a\0b"));
  printf(ID("%d\n"), i, ID(i));
  printf("%d\n", i, ID(i));
  printf(ID("abc" + 1));
  Q("%y\n", i);
  Q("%d %d\n", i);
  Q("%s\n", i);
  P("%s\n", i);
  P("%d\n", (long)i);
  S(b, "%s", i);
  S(b, "%d %d", i);
}
void g1(char *b, int i) {
  printf("%s\n", ID(i));
  printf(ID("%s\n"), ID(i));
  printf(ID("%s\n"), i);
  printf(ID("%y\n"), i);
  printf(ID("%d %d\n"), i);
  P(ID("%d\n"), i, i);
  Q("%d\n", i, ID(i));
  S(b, "%d", i, ID(i));
  S(b, ID("%d"), i, i);
  S(b, "%d" "a\0b", i);
}
void f3(char *b, int i, struct T *t) {
  Q("%d\n", i, i + 1);
  S(b, "%d", i, i + 1);
  S(b, "%d", i, (i));
  S(b, "%d", i, -i);
  S(b, "%d", i, f2(i));
  S(b, "%d", i, t->m);
  S(b, "%d", i, b[0]);
  S(b, "%d", i, 7);
  S(b, "%d", i, "x");
  S(b, "%d" "\n", i, i);
  S(b, "a\0" "b");
  S(b, "ab\0");
  Q("%d\n", i, (long)i);
  Q("%d\n", i, i, i);
  Q("%d\n", i, sizeof i);
  Q("%d\n", i, &i);
  Q("%d\n", i, *b);
  Q("%d\n", i, i++);
  Q("%d\n", i, i ? 1 : 2);
}
void f4(char *b, int i, long l) {
  printf("%s\n", OBJ);
  printf(FMT, i);
  printf(FY, i);
  printf("%" PRI "\n", i);
  printf("a%" PRI "%y\n", l);
  Q2(i);
  printf("%s\n", APPLY(ID, i));
  printf("%s\n", W(i));
  Q("%s\n", W(i));
  P("%s\n", W(i));
  P(FMT, OBJ);
  Q(FMT, OBJ);
  Q("%d\n", i, OBJ);
  Q(FY, i);
  printf("%d\n", i, OBJ);
  printf("%d\n", i, W(i));
  printf("%d\n", i, APPLY(ID, i));
}
