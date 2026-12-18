// what clang++'s CFG knows of a condition: a constant alone, for the condition is converted to bool
void g(int i, int j, int k, unsigned char u)
{
    if (i * 0) { k = 1 << 40; }
    while (0 & i) { k = 1 << 42; }
    k = (i < j) == 2;
    if (0) { k = 1 << 43; }
    k = (i | 2) ? 1 << 44 : 1 << 45;
    (3 ? k : j);
    (void)u; (void)k;
}
