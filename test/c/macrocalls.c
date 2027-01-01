/* CALLS THAT THE PROGRAM'S OWN MACROS WRITE, for the driver gate (1.6.167): a format's and a size's warning at the file's
   line with clang's macro backtrace, a macro's in a macro's body, an argument over two lines, a format that a macro names */
int printf(const char *, ...);
int snprintf(char *, unsigned long, const char *, ...);
char *strcpy(char *, const char *);
#define LOG(fmt, ...) printf("log: " fmt "\n", __VA_ARGS__)
#define COPY(d, s) strcpy((d), (s))
#define SAY(x) printf("%s %d\n", x)
#define TWO(a, b) (COPY(a, b), LOG("%d", a))
#define FMT "%d %s\n"
void f(const char *s, int n, long l) {
  char b[4];
  LOG("%d %s", n, n);
  LOG("%ld", n);
  COPY(b, "much too long");
  SAY(s);
  TWO(b, "abcdefg");
  printf(FMT, s, n);
  LOG("%d",
      l);
  snprintf(b, 10, FMT, n, s);
}
/* the second call of a statement: on its own line after a comma, after another on its line, in an else, and with its
   argument on a later line -- each is found by its count among the statement's calls */
void g(int n, const char *s) {
  LOG("%d", n),
    LOG("%s", n);
  LOG("%d", n); LOG("%d", s);
  if (n) LOG("%d", n); else
    LOG("%s", n);
  n = LOG("%d", n) + LOG("%d",
                         s);
}
