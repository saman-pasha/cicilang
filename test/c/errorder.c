/* THE WORDS OF THE FILE'S TOKENS AROUND AN ERROR, for the driver gate (1.6.167): those up to the error's line before it, each
   once -- one at the error's own line too --, and those after its line after it, as clang's parser goes on */
__attribute__((unsed)) static int v1;
const const int d1 = 1;
__attribute__((hott)) int f(void) { return undeclared_fn(v1 + d1); }
__attribute__((noretrun)) void g(void);
const const int d2 = 2;
