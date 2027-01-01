/* enumerations of a thousand names and more (1.6.196): each name's value and type wherever it is asked, in the enumeration itself, in
   a constant, in a case label, in a block that has names of its own */
#include <stdio.h>
#define T(p) p##0, p##1, p##2, p##3, p##4, p##5, p##6, p##7, p##8, p##9
#define H(p) T(p##0), T(p##1), T(p##2), T(p##3), T(p##4), T(p##5), T(p##6), T(p##7), T(p##8), T(p##9)
enum big { H(A0), H(A1), H(A2), H(A3), H(A4), MID = A499 * 2 + 1, H(A5), H(A6), H(A7), H(A8), H(A9), LAST, SPAN = LAST - A000 };
enum wide { W0 = -1, H(B0), H(B1), WTOP = 0x7fffffff + (long)B199 };
enum { ANON = A999 + 1, ANON2 };
typedef enum { H(C0), C100 = 'c', C101 } named_t;
static int table[SPAN - A999] = { [LAST - A999 - 1] = LAST };
static const char *kind(enum big b) {
  switch (b) { case A000: return "first"; case MID: return "mid"; case A999: return "last but one"; case LAST: return "last"; default: return "some"; }
}
static int inner(void) {
  enum { A123 = 7, NEXT };                    /* a block's enumerator hides the file's */
  int r = A123 + NEXT;
  { enum { A123 = 1000 }; r += A123; { int A500 = 3; r += A500; } r += A500; }
  return r + A124 + (int)sizeof(enum wide);
}
int main(void) {
  named_t n = C099; enum wide w = WTOP; enum big b = LAST;
  printf("%d %d %d %d %d\n", A000, A499, MID, A500, A999);
  printf("%d %d %d %d\n", LAST, SPAN, ANON, ANON2);
  printf("%ld %d %d\n", (long)w, (int)n, C101);
  printf("%s %s %s %s %s\n", kind(A000), kind(MID), kind(A999), kind(b), kind(A321));
  printf("%d %zu\n", table[LAST - A999 - 1], sizeof table / sizeof table[0]);
  printf("%d\n", inner());
  printf("%d %d %d\n", _Generic(A500, int: 1, unsigned: 2, default: 3), _Generic(W0, int: 1, long: 2, default: 3), _Generic(b, unsigned: 1, int: 2, default: 3));
  return 0;
}
