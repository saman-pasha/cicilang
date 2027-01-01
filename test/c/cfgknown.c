int f(int); int a[4];
void g(int i, int j, int k, int *p)
{
    (3 ? k : *p);
    (0 ? k : *p);
    (f(i), (2 ? j : 2));
    ((2 ? k : 0), ++i);
    (3 ? 3 : k);
    ((int)sizeof(int) ? i : j);
    (i ? j : k);
    (i ? k : (2 ? j : k));
    (i ? k : (0 ? j : k));
    (i | 1 ? j : k);
    (i * 0 ? j : k);
    (i & 0 ? j : k);
    (i > 3 && i < 2 ? j : k);
    (i != 1 || i != 2 ? j : k);
    ((i < j) == 2 ? j : k);
    ((i < j) != 2 ? j : k);
    (!i && i ? j : k);
    (i, i | 2 ? j : k);
    ((1 ? j : k), i++);
    (i | 4 ? k : 0, i++);
}
void h(int i, int j, int k)
{
    if (i * 0) { k = 1 << 40; j = k / 0; }
    if (i | 1) { } else { k = 1 << 41; }
    while (0 & i) { k = 1 << 42; }
    for (; i > 5 && i < 3; ) { k = 1 << 43; }
    if ((i < j) == 2) { k = 1 << 44; }
    if (!i && i) k = 1 << 45; else k = 1 << 46;
    if (i || !i) k = 1 << 47; else k = 1 << 48;
    k = i * 0 ? 1 << 49 : 1 << 50;
    k = (i | 2) || (1 << 51);
    k = (i & 0) && (1 << 52);
    k = (i & 0) || (1 << 53);
    if (i * 0) { lab: k = 1 << 54; }
    if (i == 1 && i == 2) { k = 1 << 55; }
    if (i < 1 || i > 0) { } else { k = 1 << 56; }
    if (i * 1) { k = 1 << 57; }
    if (i) goto lab;
    do { k = 1 << 58; } while (i * 0);
    switch (i * 0) { case 1: k = 1 << 59; }
}
