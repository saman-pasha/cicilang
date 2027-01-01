/* cases of one value: each is refused at its line, the lowest value first, with the earlier one's place */
int f(int x) {
    switch (x) {
    case 5: return 1;
    case 2: return 2;
    case 9: return 3;
#if K == 1
    case 2: return 4;
#else
    case 9: return 5;
    case 5: return 6;
#endif
    }
    return 0;
}
