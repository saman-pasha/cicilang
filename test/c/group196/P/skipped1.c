/* the words of a file's own tokens beside groups that are skipped: none in a group, each one after it and between two */
#if 0
const const int a0 = 1;
int f0(int i) { if (i = 2) return i == 1 & 2; }
#endif
const const int a1 = 1;
#ifdef NOWHERE
const const int b0 = 1;
#elif 1
const const int b1 = 1;
#if 0
const const int c0 = 1;
#endif
const const int c1 = 1;
#else
const const int b2 = 1;
#endif
int f1(int i) {
#if 0
    if (i = 3) return 1;
#endif
    if (i = 4) return i & 3 == 1;
    return a1 + b1 + c1;
}
