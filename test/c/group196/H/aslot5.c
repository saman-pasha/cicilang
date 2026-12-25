/* what the slots hold where the scope ends is freed there: by the end, a return, a break, a continue and a goto out */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <malloc.h>
struct V { own char *data; int n; };
static int ends(int k) { struct V t[3]; for (int i = 0; i < 3; i++) t[i].data = strdup("ab"); if (k == 1) return t[1].data[0]; free(t[2].data); return k; }
static int loop(void) { int s = 0; for (int i = 0; i < 4; i++) { struct V t[2] = {0}; t[i % 2].data = strdup("cd"); if (i == 1) continue; if (i == 3) break; s += i; } return s; }
static int out(int k) { { struct V t[2] = {0}; t[k].data = strdup("ef"); if (k) goto done; t[1].data = strdup("gh"); } done: return k; }
static int all(void) { int r = 0; for (int i = 0; i < 20; i++) r += ends(0) + ends(1) + loop() + out(0) + out(1); return r; }
int main(void) {
    all(); size_t a = mallinfo2().uordblks; int r = all();   /* the first round fills glibc's own lists of freed blocks */
    size_t b = mallinfo2().uordblks; printf("%d %s\n", r, a == b ? "none left" : "LEFT"); return 0;
}
