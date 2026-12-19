/* embs.c -- the files of a run for -M and its kin (1.6.183): -isystem's header, which -MM leaves out, a header that marks itself
   a system header, which -MM keeps, #include_next, a path written with `./', #embed's file and __has_embed's */
#include <s.h>
#include "ps.h"
#include <nx.h>
#include "./e.h"
static const char t[] = {
#embed "emb.txt"
};
#if __has_embed("f.h")
#endif
int main(void) { return S + PS + NX1 + NX2 + IM + PI + (int)sizeof t - 33; }
