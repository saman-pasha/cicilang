/* A pointer whose roads hold new memory and a borrow has a state of its own (1.6.139; the owner's decision of
   2026-12-14), refused at a free and at its end: the program keeps the two values in two pointers, and these forms
   stay taken -- built as C and as C++ */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int argc, char **argv) {
    char *mem = (char *)malloc(8);
    if (!mem) return 1;
    strcpy(mem, "mem");
    const char *p = argc > 5 ? "lit" : mem;      /* a borrow on each road: mem is freed by its own name */
    printf("%s\n", p);
    char *q = argc > 5 ? argv[0] : mem;
    printf("%s\n", q);
    free(mem);
    char *r = (char *)malloc(4);
    if (argc > 5) { free(r); r = (char *)malloc(8); }   /* new memory on each road */
    free(r);
    char *s = (char *)(argc > 5 ? malloc(4) : malloc(8));   /* new memory on each road of a conditional */
    free(s);
    const char *t = "a";
    if (argc > 5) t = argv[0];                    /* a borrow on each road */
    printf("%c\n", t[0]);
    char *u = (char *)malloc(4);
    if (argc > 5) { free(u); u = argv[0]; } else { free(u); u = argv[0]; }   /* freed on each road, then a borrow */
    printf("%d\n", u == argv[0]);
    return 0;
}
