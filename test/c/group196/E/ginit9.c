/* constants that clang takes with a word: a zero that is no literal, a truth value of an address, a sign, a qualifier */
int x, arr[3]; const int ci = 1; enum { Z }; int *u = Z; int *q = 1 - 1; unsigned char *us = "ab"; int *p = &ci; _Bool b = &x, b2 = "s", b3 = arr;
void take(_Bool); int *f(int k) { _Bool l = arr; take(&x); int *r = Z; return k ? r : u; }
