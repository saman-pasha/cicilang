/* one file read under no -D, then under -DWITH_FNS, then under none again: each read its own (1.6.161, the store's key) */
#ifdef WITH_FNS
int f1(void) { return 1; }
int f2(void) { return 2; }
#endif
int main(void) {
#ifdef WITH_FNS
  return f1() + f2() - 3;
#else
  return 0;
#endif
}
