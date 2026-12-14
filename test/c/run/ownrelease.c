/* `own(fn)' at an owner's declaration names its release (1.6.138; the owner's decision of 2026-12-14): a store over an
   element, the drain of a block's own array and of a struct's, and a hand release call fn where they called free --
   built as C and as C++ */
#include <stdio.h>
#include <stdlib.h>
#include <fts.h>
static int closes;
static void counted(own FILE *f) { closes++; fclose(f); }
static own(counted) FILE *files[2];        /* static storage: a store frees the old element, nothing drains the rest */
static own(counted) FILE *journal;         /* an own pointer of static storage: an own array of one element */
struct pool { own(counted) FILE *f[3]; int n; };
struct box { own char *name; };
static int boxes;
static void box_close(own struct box *b) { boxes++; free(b->name); free(b); }   /* the program's own release: a move, the
                                                                                    struct's own fields go with it */
static int peek(FILE **pf) { return *pf != 0; }   /* `&many[1]' for a `FILE **': the release is no qualifier of C's */
#define opened() fopen("/dev/null", "r")   /* the C library's: no call that may throw in C++ */
static void block(void) {
    own(counted) FILE *local[3] = {0};
    local[0] = opened();
    local[2] = opened();
    local[2] = opened();                   /* the old element released: 1 */
    printf("block, before its end: %d\n", closes);
}                                          /* the drain releases two: 3 */
static void pooled(void) {
    own struct pool *p = (struct pool *)calloc(1, sizeof(struct pool));
    p->f[0] = opened();
    p->f[1] = opened();
    p->f[1] = opened();                    /* 1 */
    free(p);                               /* the struct's drain releases two: 3 */
}
int main(void) {
    files[0] = opened();
    files[0] = opened();                   /* 1 */
    files[1] = opened();
    counted(move(files[1]));               /* a hand release of the element: 2 */
    journal = opened();
    journal = opened();                    /* 3 */
    printf("statics: %d\n", closes);
    closes = 0; block(); printf("block: %d\n", closes);
    closes = 0; pooled(); printf("pool: %d\n", closes);
    own(fclose) FILE *one = opened();
    own(fclose) FILE *many[2] = {0};
    many[1] = opened();
    many[1] = opened();
    fclose(one);
    printf("peek: %d\n", peek(&many[1]));  /* no owner live here but the arrays, which a throw's unwinding drains in C++ */
    char *paths[] = {".", 0};
    own(fts_close) FTS *walks[2] = {0};    /* a release of the C library that no rule of the closers names */
    walks[0] = fts_open(paths, FTS_PHYSICAL | FTS_NOSTAT, 0);
    walks[1] = fts_open(paths, FTS_PHYSICAL | FTS_NOSTAT, 0);
    fts_read(walks[0]);                    /* a walk read once: glibc's fts_close of one never read reads a field never set */
    fts_read(walks[1]);
    fts_close(walks[0]);                   /* consumed by its release, the slot emptied: the drain releases walks[1] alone */
    own(fts_close) FTS *walk = fts_open(paths, FTS_PHYSICAL | FTS_NOSTAT, 0);
    if (walk) { fts_read(walk); fts_close(walk); }
    printf("walks: %d %d\n", walks[0] == 0, walks[1] != 0);
    own(fts_close) FTS *tied tie paths = fts_open(paths, FTS_PHYSICAL | FTS_NOSTAT, 0);
    if (tied) { fts_read(tied); fts_close(tied); }   /* a library's release frees: a tied owner may go so */
    own(box_close) struct box *bx = (struct box *)calloc(1, sizeof(struct box));
    if (bx) { bx->name = (char *)malloc(4); box_close(bx); }
    printf("boxes: %d\n", boxes);
    printf("%d %d\n", files[0] != 0, files[1] == 0);
    return 0;
}
