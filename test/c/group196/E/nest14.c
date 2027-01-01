/* the end of a function that only a nested label's road reaches */
int f1(int x) { switch (x) { default: return 1; { case 2: x++; } }
}
int f2(int x) { switch (x) { case 1: return 2; default: return 3; for (;;) { case 4: break; } }
}
int f3(int x) { switch (x) { default: return 1; while (x) { case 2: return 5; } }
}
int f4(int x) { for (;;) { switch (x) { default: return 1; { case 2: x++; } } }
}
int f5(int x) { do { switch (x) { default: return 1; if (x) { case 2: break; } else { case 3: return 7; } } } while (0);
}
int main(void) { return f1(1) + f2(1) + f3(1) + f4(1) + f5(1); }
